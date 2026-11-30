## How it works

APB UART with an SPI-to-APB bridge. All sequential logic uses clk at 25 MHz (40 ns). UART RX and CTS and the SPI input signals pass through two-stage synchronizers. The RTL in src is byte-identical to the restored B0 baseline; see RTL_B0_SHA256.json.

## How to test

Drive RX, CTS_N and SPI_CS_N high while idle. Assert rst_n low for several clock cycles. Access APB registers using the 56-bit SPI frame: 8 command bits, 8 turnaround bits, 32 data bits and 8 status bits. SPI SCLK must be slow enough to be sampled by clk. The included Verilog integration test checks reset idle outputs and reads reset BAUD=0x0000900d using command 0x05. The Python file only waits for the Verilog result through cocotb.

This integration test does not replace the full T01-T15/B01 regression in the local Code/tb directory. Gate-level integration test results do not establish timing closure.

## External hardware

A 25 MHz clock, reset, UART RX/TX with CTS/RTS and an SPI host. ui[0:4] are RX, CTS_N, SPI_CS_N, SPI_SCLK, SPI_MOSI. uo[0:6] are TX, RTS_N, SPI_MISO, TX_DONE, RX_DONE, PARITY_ERR, IRQ. Bidirectional pins are inputs and are unused by the design.
