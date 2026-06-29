# FPGA – UART Transceiver with 7-Segment Display

A Verilog implementation of a UART transmitter/receiver for an Intel/Altera
Cyclone IV FPGA, with received data shown on LEDs and two 7-segment displays.
Built as part of an Electronic Circuit Design (ECD) FPGA assignment.

## Overview

The design transmits a fixed test byte (`8'b00001111`) over UART whenever a
push button is pressed, and simultaneously receives UART data on the `rx`
line. Received bytes are displayed on 8 LEDs and decoded into two hex digits
on a pair of 7-segment displays.

```
            ┌────────────┐
 tx_start ─►│            │
 reset    ─►│  uart_top  │──► tx
            │            │
 rx        ►│            │──► LED[7:0]
            │            │──► HEX0 (lower nibble)
            └────────────┘──► HEX1 (upper nibble)
```

## Module Breakdown

| File | Description |
|---|---|
| `uart_top.v` | Top-level module; wires up TX/RX cores, button synchronization/edge detection, LED output, and 7-seg decoders |
| `uart_tx.v` | UART transmitter — shifts out start bit, 8 data bits, and stop bit at a fixed bit period |
| `uart_rx.v` | UART receiver — detects start bit, samples 8 data bits mid-period, and flags `rx_done` on completion |
| `baud_gen.v` | Standalone baud-rate tick generator (parameterized by clock/baud rate) — included for reference, not currently wired into `uart_top` |
| `seven_seg_decoder.v` | Combinational 4-bit hex-to-7-segment decoder |
| `uart_tb.v` | Testbench exercising the UART TX/RX loopback path |

## Key Parameters

- **Clock:** 50 MHz (`CLOCK_50`)
- **Baud rate:** 9600 (derived from `CLKS_PER_BIT = 5208` in `uart_tx.v` / `uart_rx.v`)
- **Frame format:** 1 start bit, 8 data bits, 1 stop bit, no parity

## Target Device

- **Family:** Cyclone IV E
- **Device:** EP4CE22F17C6

## Project Files

| File | Purpose |
|---|---|
| `uart_top.qpf` | Quartus project file |
| `uart_top.qsf` | Quartus settings file (device + assignments) |
| `FPGA_ECD.pdf` | Project report / write-up |

## Simulation

The included testbench (`uart_tb.v`) drives `tx_start` and checks that
`rx_data`/`rx_done` correctly reflect the transmitted byte over a TX→RX
loopback. Simulate with ModelSim or any Verilog simulator, e.g.:

```bash
vlog uart_top.v uart_tx.v uart_rx.v baud_gen.v seven_seg_decoder.v uart_tb.v
vsim -c uart_tb -do "run -all"
```

## Building for Hardware

1. Open `uart_top.qpf` in Quartus.
2. Assign physical pins for `CLOCK_50`, `reset`, `tx_start`, `tx`, `rx`,
   `LED[7:0]`, `HEX0[6:0]`, `HEX1[6:0]` to match your board (no pin
   locations are committed in `uart_top.qsf` yet).
3. Compile and program the `.sof` onto the FPGA.

## Notes / Possible Improvements

- `baud_gen.v` is not currently instantiated in `uart_top.v` — TX/RX use a
  hardcoded `CLKS_PER_BIT`, so baud rate isn't yet parameterized at the top level.
- No pin assignments are committed in `uart_top.qsf`; these need to be set
  per target board before synthesis.
- `data_in` in `uart_top.v` is hardcoded; could be extended to transmit
  switch/button input instead of a fixed test pattern.

## License

MIT
