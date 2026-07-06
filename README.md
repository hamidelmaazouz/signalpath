# signalpath

HDL learning project targeting the **RZ-EasyFPGA** board with an Intel Cyclone IV E FPGA. Covers the full hardware lifecycle: RTL design in Verilog, simulation with iverilog, synthesis with Quartus (via Docker), and flashing to the board with openfpgaloader.

## Board

| | |
|---|---|
| **FPGA** | Intel Cyclone IV E — EP4CE6E22C8N |
| **Logic Elements** | 6,272 |
| **Clock** | 50 MHz crystal oscillator (PIN_23) |
| **LEDs** | 4× (D1–D4) |
| **Buttons** | 4× (S1–S4, active-low) |
| **Buzzer** | Piezo on PIN_110 |
| **7-segment** | 4-digit multiplexed display |
| **VGA** | R-2R resistor DAC |
| **I2C** | LM75A temperature sensor, AT24C08 EEPROM |
| **PS/2** | Keyboard connector |

Pin constraints for all peripherals live in [`common/rz_easyfpga_pins.tcl`](common/rz_easyfpga_pins.tcl).

## Projects

| Module | Description |
|--------|-------------|
| [`buzzer_test/`](buzzer_test/) | Clock divider generates 1 kHz square wave on the piezo buzzer |

## Prerequisites

```bash
# Simulation
brew install icarus-verilog   # iverilog + vvp
brew install --cask surfer    # waveform viewer (or gtkwave)

# Synthesis (Quartus runs inside Docker)
# Install Docker Desktop for Mac, then build the image:
docker build -t quartus-prime-lite:18.1 tooling/altera/quartus-prime-lite/v18/

# Flashing
brew install openfpgaloader
# Connect the board via USB-Blaster cable before running `make flash`
```

## Makefile targets

Each project with a Makefile (`blink/`, `buzzer_test/`) supports:

| Target | What it does |
|--------|--------------|
| `make sim` | Compile Verilog + testbench with iverilog, run with vvp, emit `simulation.vcd` |
| `make view` | Run sim then open waveform in Surfer |
| `make view-gtk` | Run sim then open waveform in GTKWave |
| `make compile` | Synthesize with Quartus 18.1 inside Docker (AMD64 emulation on Apple Silicon) |
| `make flash` | Program the RBF bitstream to the board via USB-Blaster |
| `make all` | Run `sim` + `compile` (default) |
| `make clean` | Remove simulation and Quartus build artifacts |

## Toolchain overview

```
Verilog RTL
    │
    ├─ iverilog + vvp ──► simulation.vcd ──► Surfer / GTKWave
    │
    └─ Quartus (Docker) ──► .sof ──► .rbf ──► openfpgaloader ──► FPGA
```

## Tooling

The `tooling/` directory contains Dockerfiles for two Quartus versions:

- **v18** — Quartus Prime Lite 18.1 (stable, used by current Makefiles)
- **v25** — Quartus Prime Lite 25.1 (modern, drop-in replacement)

## License

[Apache License, Version 2.0](LICENSE)

You are free to use, modify, and distribute this work. Contributors grant a royalty-free patent licence for their contributions; asserting patents against users of this project terminates that licence.
