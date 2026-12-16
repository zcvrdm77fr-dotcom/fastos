"""Render the FastOS wallpaper without a graphics stack or network access."""
from math import sin, exp, pi
from struct import pack
from zlib import compress, crc32
from pathlib import Path
import sys

def chunk(tag, data):
    return pack(">I", len(data)) + tag + data + pack(">I", crc32(tag + data))

def render(width, height):
    # Precompute cross sections of an aurora curtain and its reflected light.
    columns = []
    for i in range(width):
        x = i / width
        crest = .49 + .105*sin(x*6.2 + .3) - .205*exp(-((x-.74)/.18)**2)
        folds = .012*sin(x*38) + .007*sin(x*77+1)
        fringe = .59 + .055*sin(x*7.7) - .09*sin(x*4.4-2)
        ray = .84 + .06*sin(x*420) + .05*sin(x*816) + .04*sin(x*215)
        columns.append((crest+folds, fringe, ray, .18+.81*exp(-((x-.7)/.34)**2)))
    pixels = bytearray()
    for j in range(height):
        y = j / height
        pixels.append(0)
        for a,b,ray,light in columns:
            u, v = y-a, y-b
            violet = light*exp(-(u/(.19 if u<0 else .06))**2)*ray
            violet += light*.4*exp(-(u/.009)**2)
            ice = light*exp(-(v/(.094 if v<0 else .024))**2)*ray
            halo = light*exp(-((y-.38)/.36)**2)
            pixels.extend((int(8+23*halo+83*violet+8*ice),
                           int(9+15*halo+43*violet+132*ice),
                           min(255,int(22+55*halo+134*violet+130*ice))))
    header = pack(">2I5B", width, height, 8, 2, 0, 0, 0)
    return (b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',header)
            +chunk(b'IDAT',compress(pixels,6))+chunk(b'IEND',b''))

if __name__ == '__main__':
    width = int(sys.argv[2]) if len(sys.argv)>2 else 3840
    Path(sys.argv[1]).write_bytes(render(width,width*9//16))
