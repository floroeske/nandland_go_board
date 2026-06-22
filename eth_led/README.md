# Control LEDs with UDP packets on the Nandland Go Board

Send UDP packets to the Nandland Go Board to control the LEDs.

This is inspired and somewhat based on the IP blocks and examples from:

https://github.com/HDLForBeginners/Toolbox/

## LAN8720

The LAN8720 is a cheap 100Mbits ethernet PHY and it can be used with the Nandland Go board.

I modified my LAN8720 to use a PMOD compatible pin mapping. I used modified it the way it is described here:

https://github.com/enjoy-digital/liteeth/issues/66


The adapter needs to be plugged in upsite down.

## Clock

Using REFCLK from LAN8720 as main clock. I tried to disable
the clock on the LAN8720 board but there is no PLL on the
nandland go board to generate a 50Mhz clock from the 25Mhz
main oscilator.

## Network Configuration

The IP address on the FPGA is hardcoded to 192.168.1.100.
The IP address of the PC should be set to 192.168.1.101.

There is no ICMP and ARP on the FPGA to send packets to
the FPGA a manual ARP entry need to be added to the ARP table.

```
sudo arp -s 192.168.1.100 e86a64e7e830
```

## Dependencies for Debian

```
sudo apt install yosys nextpnr-ice40 fpga-icestorm net-tools
```


## Compile and run

```
make
make program
make arp-entry
make blink
```
