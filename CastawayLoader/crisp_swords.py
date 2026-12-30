"""Switch equipped sword fills to Flash's non-smoothed clipped bitmaps.
Run with the fitted CW2 Resprites SWF and an output shapes directory.
"""
from fit_swords import grips,parse
from pathlib import Path
import struct,sys

def sharpen(body,bitmap):
    marker=b'\x41'+struct.pack('<H',bitmap)
    assert body.count(marker)==1,'Unexpected fill layout'
    i=body.index(marker)
    return body[:i]+b'\x43'+body[i+1:]

def build(movie,dest):
    dest.mkdir(parents=True,exist_ok=True)
    for j in grips:
        data=sharpen(movie[2,j-1],j-2)
        (dest/f'{j-1}.bin').write_bytes(data)
if __name__=='__main__':
    build(parse(sys.argv[1]),Path(sys.argv[2]))
