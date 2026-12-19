# Parameterized UART Transceiver (Verilog)

A clean, synthesizable 8N1 UART Transmitter (`uart_tx`) and Receiver (`uart_rx`) with a 2-flop input synchronizer for metastability protection, mid-bit start-edge glitch rejection, and a self-checking loopback testbench.

## Architecture
- **`rtl/uart_tx.v`:** 4-state FSM (`IDLE`, `START`, `DATA`, `STOP`), parameterized `CLKS_PER_BIT`, LSB-first shifting, single-cycle `tx_done` pulse.
- **`rtl/uart_rx.v`:** 2-FF synchronizer on `rx_in`, mid-bit start verification, stop-bit framing check before asserting `rx_valid`.
- **`tb/tb_uart_loopback.v`:** End-to-end TX -> RX loopback verification across `0xA5`, `0x3C`, `0x00`, and `0xFF`.

## How to Run
    verilator --lint-only -Wall --top-module uart_tx rtl/uart_tx.v
    verilator --lint-only -Wall --top-module uart_rx rtl/uart_rx.v
    iverilog -o loopback.vvp rtl/uart_tx.v rtl/uart_rx.v tb/tb_uart_loopback.v
    vvp loopback.vvp
    gtkwave uart_loopback.vcd &

## Simulation Waveforms

### UART TX (`uart_tx.vcd`)
8N1 serial transmission verifying `shift_reg`, `bit_idx`, FSM state transitions, and `tx_out`.

![UART TX GTKWave Waveform](docs/uart_tx_waveform.png)

### UART Loopback (`uart_loopback.vcd`)
End-to-end TX-to-RX serial loopback verification with received bytes (`A5`, `3C`, `00`) and `rx_valid` pulses.

![UART Loopback GTKWave Waveform](docs/uart_loopback_waveform.png)
