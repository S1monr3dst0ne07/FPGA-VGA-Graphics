from PIL import Image 
import sys
import serial

im = Image.open(sys.argv[1])
pixs = im.load()
ser = serial.Serial('COM8', 115200)


width  = 640 >> 2
height = 480 >> 2

for y in range(height):
    for x in range(width):

        color = pixs[x,y]

        r = int((color[0] / 255.0) * 15)
        g = int((color[1] / 255.0) * 15)
        b = int((color[2] / 255.0) * 15)

        ser.write(bytes([b, g, r]))




