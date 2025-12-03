from PIL import Image 
import sys

im = Image.open(sys.argv[1])
pixs = im.load()

out = open("img.hex", "w")

s_im = Image.new("RGB", (162, 120))
s_pix = s_im.load()


width  = 160
height = 120

for y in range(height):
    for x in range(width):

        color = pixs[x,y]

        r = int((color[0] / 255.0) * 15)
        g = int((color[1] / 255.0) * 15)
        b = int((color[2] / 255.0) * 15)

        q = lambda x: (x >> 4) << 4
        s_pix[x,y] = tuple(map(q, color))

        addr = x + y * width
        x = 0;
        x = (x << 4) + b;
        x = (x << 4) + g;
        x = (x << 4) + r;
        out.write(bin(int(x))[2:].zfill(12) + "\n")

s_im.save("sample.png")


