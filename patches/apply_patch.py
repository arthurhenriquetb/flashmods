#!/usr/bin/env python3
"""Apply the Flashmods BPS patches; Python 3 standard library only."""
import argparse
import hashlib
import json
import struct
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent
def sha(data):
    return hashlib.sha256(data).hexdigest()

def normalize(data):
    if len(data)<8:
        raise ValueError("Arquivo SWF incompleto.")
    if data[:3] == b'CWS':
        data = b'FWS' + data[3:8] + zlib.decompress(data[8:])
    elif data[:3] != b'FWS':
        raise ValueError("Formato SWF não suportado (use FWS ou CWS).")
    if struct.unpack_from('<I', data, 4)[0] != len(data):
        raise ValueError("Comprimento SWF inválido.")
    return data

def decode(source, patch):
    if len(patch)<19 or patch[:4]!=b'BPS1':
        raise ValueError("Patch BPS inválido.")
    limit=len(patch)-12
    expected_source,expected_target,expected_patch=struct.unpack_from('<III',patch,limit)
    if zlib.crc32(source)!=expected_source or zlib.crc32(patch[:-4])!=expected_patch:
        raise ValueError("CRC incorreto no original ou patch.")
    cursor=4
    def read_number():
        nonlocal cursor
        result=0
        multiplier=1
        while cursor<limit:
            x=patch[cursor];cursor+=1
            result+=(x&127)*multiplier
            if x&128:
                return result
            multiplier <<= 7
            result+=multiplier
            if multiplier>1<<53:
                break
        raise ValueError("Número BPS inválido.")
    source_size,target_size,metadata_size=read_number(),read_number(),read_number()
    if source_size!=len(source) or target_size>100_000_000 or cursor+metadata_size>limit:
        raise ValueError("Comprimentos BPS inválidos.")
    cursor+=metadata_size
    output=bytearray()
    source_offset=target_offset=0
    while len(output)<target_size:
        action=read_number();length=(action>>2)+1;kind=action&3
        if len(output)+length>target_size:
            raise ValueError("Ação ultrapassa o tamanho final.")
        if kind==0:
            start=len(output)
            if start+length>len(source):raise ValueError("Leitura fora do original.")
            output.extend(source[start:start+length])
        elif kind==1:
            if cursor+length>limit:raise ValueError("Dados literais incompletos.")
            output.extend(patch[cursor:cursor+length]);cursor+=length
        elif kind==2:
            n=read_number();source_offset+=(n>>1)*(-1 if n&1 else 1)
            if source_offset<0 or source_offset+length>len(source):
                raise ValueError("Cópia fora do original.")
            output.extend(source[source_offset:source_offset+length]);source_offset+=length
        else:
            n=read_number();target_offset+=(n>>1)*(-1 if n&1 else 1)
            for _ in range(length):
                if not 0<=target_offset<len(output):raise ValueError("Cópia fora do resultado.")
                output.append(output[target_offset]);target_offset+=1
    if cursor!=limit or zlib.crc32(output)!=expected_target:
        raise ValueError("CRC final incorreto ou dados excedentes.")
    return bytes(output)

def apply(path, output=None):
    source=normalize(path.read_bytes())
    choices=json.loads((ROOT/'manifest.json').read_text(encoding='utf-8'))
    m=next((x for x in choices if x['base_fws_sha256']==sha(source)),None)
    if m is None:
        raise ValueError("Este SWF não corresponde a nenhuma base compatível. Confira o SHA-256 no manifest.json.")
    patch=(ROOT/m['patch']).read_bytes()
    if sha(patch)!=m['patch_sha256']:raise ValueError("SHA-256 do patch incorreto.")
    target=decode(source,patch)
    if sha(target)!=m['target_fws_sha256']:raise ValueError("SHA-256 FWS incorreto.")
    compressed=b'CWS'+target[3:8]+zlib.compress(target[8:],m['zlib_level'])
    if sha(compressed)!=m['target_sha256']:
        print("Aviso: esta versão do zlib comprime de forma diferente. O FWS validado será salvo.",file=sys.stderr)
        compressed=target
    dest=output or path.with_name(m['target_filename'])
    if dest.resolve()==path.resolve() or dest.exists():
        raise ValueError("O destino já existe; escolha outro nome para preservar o original.")
    dest.write_bytes(compressed)
    print(f"OK: {dest} | SHA-256: {sha(compressed)}")

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('original',type=Path,help='SWF original')
    parser.add_argument('-o','--output',type=Path,help='Destino do SWF modificado')
    args=parser.parse_args()
    try:apply(args.original,args.output)
    except (OSError,ValueError,zlib.error) as e:sys.exit(f"Erro: {e}")
