# CCD Timing Generator (IceBreaker iCE40)

![iCEBreaker](images/icebreaker.jpg)

This project generates CCD control timing signals on an **iCEBreaker (iCE40UP5K)**.
Current tag: **v1.0-timing** (working **MCLK / ICG / SH**).

> Note: Polarity in this README refers to FPGA output pins. If you use an external inverter, interpret accordingly.

---

## Pinout / PCF Mapping (`icebreaker.pcf`)

| Signal  | Dir | FPGA pin | Header    | Purpose |
|--------:|:---:|:--------:|:----------|:--------|
| `clk`   | IN  | 35       | —         | 12 MHz base clock input |
| `mclk`  | OUT | 4        | PMOD1A1   | Master clock (2 MHz, 50% duty) |
| `rst_n` | IN  | 2        | PMOD1A2   | Active-low reset |
| `icg`   | OUT | 43       | PMOD1B1   | ICG timing output |
| `sh`    | OUT | 38       | PMOD1B2   | SH timing output |

PCF lines:
```pcf
set_io clk   35
set_io mclk  4   # pmod1a1
set_io rst_n 2   # pmod1a2
set_io icg   43  # pmod1b1
set_io sh    38  # pmod1b2
---

## Timing (v1.0)

### MCLK
- 2 MHz
- 50% duty cycle

### ICG
- HIGH: 10 µs
- Total period: 7.5 ms

### SH
- LOW: 4 µs
- HIGH: 16 µs
- 500 ns delayed after ICG rising
---

## Build

```bash
make clean
make
build/top.bin

sudo iceprog build/top.bin

In Windows PowerShell:
usbipd list
usbipd bind --busid <BUSID>
usbipd attach --wsl --busid <BUSID>

In WSL:
lsusb
sudo iceprog build/top.bin
