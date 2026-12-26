**<ins>SPI Writeup and Research:</ins>**

A SPI stands for Serial Peripheral Interface. It is used to allow two chips to pass data using only a few wires. It is described as "Serial" as it means the bits travel one at a time through. In the SPI, one chip is called the "controller" which decides when a transfer happens and provides the clock while the other is called the "peripheral", which follows along. "controller" is also known as "master" in certain versions while "peripheral" is also called the "slave".

There are four wires that are used and their jobs as followed:
SCLK- This wire is driven by the controller. It's job is to havbe the clock that sets the pace for the whole SPI
MOSI- This wire is also driven by the controller. It's job is to send data going from the controller to the peripheral and means "Master output, Slave input".
MISO- This wire is driven by the peripheral. It's job is to send data coming from the peripheral to the controller. It means "Master Input, Slave Output"
CS_n- This wire is driven by the controller. It acts as the chip select. 0 means that the peripheral is being talked to. It uses the _n in its name to describe how it is active when it is at 0.


**Overall theory behind the SPI**-

Each side of the SPI holds a byte in a shift register, which is a row of storage bits that can all slide over by one. The two registers are connected in a loop through MOSI and MISO. Every clock cycle, each side sends one bit one receives one bit. After eight cycles they have swapped bytes. This means SPI always sends and receives at the same time. However, if you jsut want to read, you have to send something, which can be just zeroes.
The SPI is synchronous, so the master sends the clock along with the data, so the two chips do not have to agree on a speed unlike the UART. The clock just needs to be slow enough for the peripheral and for the wiring.

**Timings and SPI modes**-

Because data needs to settle before it can be read, one clock edge is used to change the data and the other is used to read it so that it settles. Two settings decide how this works, CPOL and CPHA. CPOL is the level the clock rests at. CPHA chooses whether data is read on the first or second edge of each clock cycle.

Mode	CPOL	CPHA	Clock rests	Data is read on
0	    0	    0	    Low	        Rising edge
1	    0	    1	    Low	        Falling edge
2	    1	    0	    High	      Falling edge
3	    1	    1	    High	      Rising edge

This is the different modes that the SPI can use. In my design, I use mode 0, so the clock rests low, data is read when it rises, and data changes when it falls.


**The overall idea of the design**-

The module is an SPI master that transfers 8 bits, with the most significant leftmost bit first. It has 3 different working parts: 
- A clock divider that sets the speed.
- Control logic that starts, counts, and stops a transfer.
- Shift registers that move the data.
To use it, you first place a byte on tx_data and set start to 1 for one clock cycle so that it can do its whole entire function. Once done pulses, the received byte should be on rx_data.


