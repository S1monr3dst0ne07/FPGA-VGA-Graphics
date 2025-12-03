
#define CLK_PIN 1
#define DAT_PIN 0
#define RST_PIN 4

#define write digitalWrite

void setup() 
{
    Serial.begin(115200);
    DDRD |= (1 << CLK_PIN);
    DDRD |= (1 << DAT_PIN);
    DDRD |= (1 << RST_PIN);
}
void wait()
{
    delayMicroseconds(2);
}
void clock()
{
    wait();
    PORTD |=  (1 << CLK_PIN);
    wait();
    PORTD &= ~(1 << CLK_PIN);
}

void send_bit(bool bit)
{
    PORTD &= ~(1 << DAT_PIN);
    PORTD |=  (bit << DAT_PIN);

    clock();
}
void reset()
{
    PORTD |=  (1 << RST_PIN);
    clock();
    PORTD &= ~(1 << RST_PIN);
}

void send_var(unsigned short x, char n)
{
    for (char i = 0; i < n; i++)
        send_bit((x >> i) & 1);
}

void set_pixel_raw(int addr, int pixel)
{
    reset();
    send_var(0b0001, 4); //command
    send_var(pixel, 12); //pixel
    send_var(addr,  20); //address 
}

void set_pixel(int x, int y, char r, char g, char b)
{
    int addr = x + y * (640 >> 2);
    int pixel = (r << 8) | (g << 4) | b;
    set_pixel_raw(addr, pixel);
}

char get()
{
    while (!Serial.available());
    return Serial.read();
}

void loop() 
{
    for (int y = 0; y < (480 >> 2); y++)
    for (int x = 0; x < (640 >> 2); x++)
    {
        char r = get();
        char g = get();
        char b = get();
        set_pixel(x, y, r, g, b);
    }


}
