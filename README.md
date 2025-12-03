# FPGA VGA Graphics Implementation
This repo contains an implementation of a VGA signal generator and video buffer.
Image data is stream from the PC over UART to an Arduino Micro, 
which translates to SPI and relays the data to the FPGA.
The FPGA contains an SPI receiver and image command interpreter.
Image data into written into VRAM from where the VGA signal is generated,
thus the image becomes visible on the screen.

![Setup](assets/setup.png)
![Proof](assets/proof.png)





