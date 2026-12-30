"""Build native DefineSprite placements for the CW2 Resprites art.
Run with python fit_swords.py stock.swf resprites.swf output_directory.
Both SWFs must be the standard Castaway 2 1.30 movies.
"""
from pathlib import Path
import struct, zlib, sys, math

# Character ID, pixel coordinates under the hand in the unmodified upload.
grips = {4347:(11,10.5),4353:(10.5,8),4356:(11,9.5),4362:(11,9),4365:(11,8),4368:(11,12)}
def parse(path):
    b=Path(path).read_bytes()
    body=zlib.decompress(b[8:]) if b[:3]==b'CWS' else b[8:]
    i=(5+4*(body[0]>>3)+7)//8+4
    result={}
    while i<len(body):
        header=struct.unpack_from('<H',body,i)[0];i+=2
        code,n=header>>6,header&63
        if n==63:
            n=struct.unpack_from('<I',body,i)[0];i+=4
        if code in (2,36,39):
            result[code,struct.unpack_from('<H',body,i)[0]]=body[i:i+n]
        i+=n
    return result

def geometry(movie,id):
    bmp=movie[36,id-2]
    assert bmp[2]==5
    w,h=struct.unpack_from('<HH',bmp,3)
    pixels=zlib.decompress(bmp[7:])
    assert len(pixels)==w*h*4
    # Ignore transparent padding and faint antialiasing around the tip.
    tip=1+max(i%w for i,a in enumerate(pixels[::4]) if a>=128)
    bits=''.join(format(k,'08b') for k in movie[2,id-1][2:12])
    n=int(bits[:5],2)
    def coord(i):
        v=bits[5+n*i:5+n*(i+1)]
        return (int(v,2)-int(v[0])*2**n)/20
    l,r,t,b=map(coord,range(4))
    assert (r-l,b-t)==(w,h), 'Non-native bitmap mapping'
    return l,t,tip

def pair(x,y):
    n=1+max(abs(x),abs(y)).bit_length()
    return format(n,'05b')+format(x%(1<<n),f'0{n}b')+format(y%(1<<n),f'0{n}b')

def placement(scale,tx,ty):
    s=round(scale*65536)
    bits=('0' if s==65536 else '1'+pair(s,s))+'0'+pair(round(tx*20),round(ty*20))
    bits+='0'*(-len(bits)%8)
    return int(bits,2).to_bytes(len(bits)//8,'big')

def build(stock,art,dest):
    dest.mkdir(parents=True,exist_ok=True)
    for i,(gx,gy) in grips.items():
        old_x,_,old_tip=geometry(stock,i)
        x,y,tip=geometry(art,i)
        # Bind the handle to (0,0) in weaponMC space, with one uniform
        # transform preserving the original projected reach along the blade.
        reach=old_tip+old_x
        scale=reach/(tip-gx)
        tx,ty=-(x+gx)*scale,-(y+gy)*scale
        source=stock[39,i]
        assert source[10:17]==bytes.fromhex('8606060100')+struct.pack('<H',i-1)
        body=source[12:17]+placement(scale,tx,ty)
        result=source[:10]+struct.pack('<H',26*64+len(body))+body+source[18:]
        (dest/f'{i}.bin').write_bytes(result)
        print(i,reach,scale,tx,ty)
if __name__=='__main__':
    build(parse(sys.argv[1]),parse(sys.argv[2]),Path(sys.argv[3]))

