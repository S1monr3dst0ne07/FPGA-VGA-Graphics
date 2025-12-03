
#define CLK_PIN 2
#define DAT_PIN 3
#define RST_PIN 4

void write(int pin, bool x)
{
    digitalWrite(pin, x);
}

void setup() 
{
    pinMode(CLK_PIN, OUTPUT);
    pinMode(DAT_PIN, OUTPUT);
    write(CLK_PIN, LOW);
    write(DAT_PIN, LOW);
}
void clock()
{
    write(CLK_PIN, HIGH);
    write(CLK_PIN, LOW);
}

void send_bit(bool bit)
{
    write(DAT_PIN, bit);
    clock();
}
void reset()
{
    write(RST_PIN, HIGH);
    clock();
    write(RST_PIN, LOW);
}

void send_var(unsigned short x, char n)
{
    for (char i = 0; i < n; i++)
        send_bit((x >> i) & 1);
}

void set_pixel_raw(unsigned short addr, unsigned short pixel)
{
    reset();
    send_var(0b0001, 4); //command
    send_var(pixel, 12); //pixel
    send_var(addr,  16); //address 
}

void set_pixel(char x, char y, char r, char g, char b)
{
    unsigned short addr = x + y * 40;
    unsigned short pixel = (r << 8) | (g << 4) | b;
    set_pixel_raw(addr, pixel);
}


void loop() 
{
    for (char g = 0; g < 15; g++)
    for (char y = 0; y < 30; y++)
    for (char x = 0; x < 40; x++)
    {
        set_pixel(x, y, g, g, g);
    }

}
