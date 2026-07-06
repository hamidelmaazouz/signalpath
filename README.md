# signalpath

An open collection of hardware design projects for learning digital design and
EDA tooling. Each project is a self-contained RTL design with a simulation
testbench and a CIRCT IR exploration suite. The source language is up to the
contributor — Verilog, SystemVerilog, VHDL, Chisel, or anything else a
supported simulator and synthesis tool can consume. The RTL and CIRCT workflows
are fully board-agnostic. Targeting a specific board requires only a
toolchain-specific constraint file and a handful of Makefile variables;
everything else stays the same.

The repository currently includes a reference setup for the
**RZ-EasyFPGA** (Intel Cyclone IV E, EP4CE6E22C8N) using Quartus. Contributions
targeting other boards and synthesis toolchains are welcome.

## Projects

| Module | Description |
|--------|-------------|
| [`buzzer_test/`](buzzer_test/) | Clock divider that generates a 1 kHz square wave on a piezo buzzer |

## Repository layout

```
boards/
  <board-name>/
    <constraints>     toolchain-specific constraint file — format varies:
                      .tcl for Quartus, .xdc for Vivado, .pcf/.lpf for
                      open-source flows (nextpnr/yosys), .cst for Gowin, …

<project>/
  <sources>           RTL source(s) — language is project-specific
  <testbench>         simulation testbench
  Makefile            simulation, synthesis, flash, and CIRCT targets
  circt/
    lit.cfg.py        lit configuration for the IR test suite
    *.mlir            self-documenting IR demos (one per CIRCT tool/concept)
    sim_driver.c      C driver for the arcilator-compiled simulation binary

tooling/
  altera/quartus-prime-lite/
    v18/              Dockerfile for Quartus Prime Lite 18.1
    v25/              Dockerfile for Quartus Prime Lite 25.1
```

## Supported boards

| Board | FPGA | Toolchain | Constraints |
|-------|------|-----------|-------------|
| RZ-EasyFPGA | Intel Cyclone IV E — EP4CE6E22C8N | Quartus Prime Lite | [`boards/rz_easyfpga/pins.tcl`](boards/rz_easyfpga/pins.tcl) |

### Porting to a different board

Three things need to change per project:

1. **Add a constraint file** under `boards/<your-board>/`. The format and
   filename depend entirely on your synthesis toolchain — for example:

   | Toolchain | Typical format |
   |-----------|----------------|
   | Intel Quartus | `.tcl` (Tcl assignments) or inline in `.qsf` |
   | Xilinx Vivado / AMD | `.xdc` (Xilinx Design Constraints) |
   | nextpnr + iCE40 | `.pcf` (Physical Constraints File) |
   | nextpnr + ECP5 | `.lpf` (Lattice Preference File) |
   | Gowin IDE | `.cst` (Constraint file) |

2. **Wire the constraint file into your project's synthesis setup** — how this
   is done varies by toolchain. For Quartus projects in this repo, edit the
   `.qsf` file: update `DEVICE` and the `source` path to your new constraint
   file.

3. **Update the Makefile** variables at the top:
   ```makefile
   FPGA_PART = <part-id-recognised-by-openfpgaloader>
   CABLE     = <programmer-cable-type>
   ```

Simulation (`make sim`), the CIRCT targets, and the lit test suite are fully
independent of the board and need no changes.

## Prerequisites

All tools listed below run on Linux, Windows, and macOS unless noted otherwise.

### Hardware lifecycle (simulation, synthesis, flashing)

| Tool | Purpose | Where to get it |
|------|---------|-----------------|
| **iverilog** + **vvp** | Simulation for Verilog/SystemVerilog designs | [steveicarus.github.io/iverilog](https://steveicarus.github.io/iverilog/) — available in most package managers |
| **Surfer** | Waveform viewer (recommended) | [surfer-project.org](https://surfer-project.org) |
| **GTKWave** | Alternative waveform viewer | [gtkwave.sourceforge.net](https://gtkwave.sourceforge.net) |
| **Quartus Prime Lite** | Synthesis and place-and-route (Altera/Intel boards) | [intel.com/quartus](https://www.intel.com/content/www/us/en/products/details/fpga/development-tools/quartus-prime/resource.html) — free download, native Windows and Linux installers |
| **openfpgaloader** | Flashes the bitstream to the board | [trabucayre.github.io/openFPGALoader](https://trabucayre.github.io/openFPGALoader/) |

#### Quartus on macOS

Quartus has no native macOS build. Intel has never shipped a macOS installer,
and Quartus 18.1 — the version used by the current projects — additionally
contains 32-bit binaries that macOS has been unable to execute since Catalina
(10.15) dropped 32-bit process support in 2019. Running Quartus in a Linux
Docker container is therefore the only practical path on macOS.

The Makefiles in this repository handle this transparently: `make compile` and
`make flash` invoke Quartus inside the container automatically.

Install [Docker Desktop](https://docs.docker.com/get-docker/) and then either
pull the pre-built image or build it locally.

**Option A — pull the pre-built image (recommended)**

```bash
docker pull hamidelmaazouz/quartus-prime-lite:18.1
# or for Quartus 25.1:
docker pull hamidelmaazouz/quartus-prime-lite:25.1
```

This is the easiest path. Building locally requires the Quartus installer
binary and device-support files, which are large proprietary downloads and are
not committed to this repository. Pulling the pre-built image skips that
entirely.

**Option B — build locally**

Download the required files from
[intel.com/quartus](https://www.intel.com/content/www/us/en/products/details/fpga/development-tools/quartus-prime/resource.html)
and place them next to the Dockerfile before building:

| Version | Dockerfile | Required files |
|---------|------------|----------------|
| 18.1 | `tooling/altera/quartus-prime-lite/v18/` | `QuartusLiteSetup-18.1.0.625-linux.run`, `cyclone-18.1.0.625.qdz` |
| 25.1 | `tooling/altera/quartus-prime-lite/v25/` | `qinst-lite-linux-25.1std-1129.run` |

```bash
docker build --platform linux/amd64 -t hamidelmaazouz/quartus-prime-lite:18.1 tooling/altera/quartus-prime-lite/v18/
docker build --platform linux/amd64 -t hamidelmaazouz/quartus-prime-lite:25.1 tooling/altera/quartus-prime-lite/v25/
```

Connect your board's programmer before running `make flash`.

### CIRCT toolchain (`circt-*` targets and lit suite)

CIRCT pins its LLVM submodule to an exact commit, so build them together from
the CIRCT repository rather than against a separately installed LLVM. The
Makefile assumes `CIRCT_BIN = /opt/llvm/circt/bin`; override on the command
line if your install prefix differs (`make circt-ir CIRCT_BIN=/your/path/bin`).

```bash
# 1. Clone CIRCT with its pinned LLVM submodule
git clone https://github.com/llvm/circt
cd circt
git submodule update --init llvm

# 2. Build LLVM + MLIR (~20 min)
cmake -S llvm/llvm -B llvm/build \
      -DLLVM_ENABLE_PROJECTS=mlir \
      -DLLVM_TARGETS_TO_BUILD="host" \
      -DCMAKE_BUILD_TYPE=Release \
      -G Ninja
ninja -C llvm/build

# 3. Build CIRCT (~10 min)
cmake -S . -B build \
      -DLLVM_DIR=$PWD/llvm/build/lib/cmake/llvm \
      -DMLIR_DIR=$PWD/llvm/build/lib/cmake/mlir \
      -DCMAKE_BUILD_TYPE=Release \
      -G Ninja
ninja -C build

# 4. Install
cmake --install build --prefix /opt/llvm/circt
```

Additional dependencies for specific targets:

| Tool | Purpose | Where to get it |
|------|---------|-----------------|
| **Z3** | SMT solver for `circt-bmc` and `circt-lec` | [github.com/Z3Prover/z3](https://github.com/Z3Prover/z3/releases) — available in most package managers |
| **lit** | Runs the `.mlir` test suite | `pip install lit` |
| **clang** or **gcc** | Compiles the arcilator LLVM IR + C driver | Any modern C compiler works |

> **Windows:** the `circt-*` Makefile targets use GNU Make and Unix shell
> conventions. Run them under WSL2 or Git Bash.

## Makefile targets

### Hardware lifecycle

| Target | What it does |
|--------|--------------|
| `make sim` | Compile the design and testbench with iverilog, run with vvp, write `simulation.vcd` |
| `make view` | Run sim then open waveform in Surfer |
| `make view-gtk` | Run sim then open waveform in GTKWave |
| `make compile` | Synthesise with the configured toolchain (Quartus via Docker for the reference setup) |
| `make flash` | Program the bitstream to the board via the configured programmer cable |
| `make all` | `sim` + `compile` (default) |
| `make clean` | Remove simulation and synthesis build artifacts |

### CIRCT pipeline

All CIRCT targets are prefixed `circt-` to avoid collisions with the hardware
flow. Each target is independent.

| Target | What it does |
|--------|--------------|
| `make circt-ir` | `circt-verilog --ir-hw` — ingest the design into hw/comb/seq MLIR |
| `make circt-ir-opt` | `circt-opt --canonicalize --cse` — canonicalise and eliminate common subexpressions |
| `make circt-emit-sv` | Lower seq registers, export synthesisable SystemVerilog |
| `make circt-synth` | `circt-synth` — synthesise combinational logic to AIG (And-Inverter Graph) |
| `make circt-arc` | `arcilator --emit-mlir` — show the Arc dialect intermediate |
| `make circt-smt` | Convert hw/comb to SMT bitvector dialect |
| `make circt-bmc` | `circt-bmc` — bounded model checking via Z3 |
| `make circt-lec` | `circt-lec` — logical equivalence checking via Z3 |
| `make circt-sim` | `arcilator --emit-llvm` — compile the hardware model to LLVM IR |
| `make circt-sim-bin` | Compile LLVM IR + `sim_driver.c` → native simulation binary, run it, write `<project>_sim.vcd` |
| `make circt-lit` | Run the `circt/` lit test suite |
| `make circt-all` | Run the full CIRCT pipeline end-to-end |
| `make circt-clean` | Remove all generated MLIR, SV, LLVM IR, and simulation artifacts |

## Toolchain overview

```
RTL design (Verilog, SV, VHDL, Chisel, …)
    │
    ├─ iverilog + vvp ──► simulation.vcd ──► Surfer / GTKWave
    │
    ├─ synthesis toolchain ──► bitstream ──► openfpgaloader ──► FPGA board
    │   (e.g. Quartus, Vivado, nextpnr/yosys)
    │
    └─ CIRCT pipeline
           │
           ├─ circt-verilog ──► hw/comb/seq MLIR
           │       │
           │       ├─ circt-opt   ──► canonicalised IR / SystemVerilog
           │       ├─ circt-synth ──► AIG netlist
           │       ├─ circt-bmc   ──► bounded model checking   (Z3)
           │       ├─ circt-lec   ──► logical equivalence check (Z3)
           │       └─ arcilator   ──► Arc dialect ──► LLVM IR
           │                                │
           │                                └─ clang + sim_driver.c
           │                                       │
           │                                       └─► native simulation binary
           │                                                 │
           │                                                 └─► *_sim.vcd ──► Surfer
           │
           └─ lit circt/ ──► self-documenting .mlir test files
```

## Tooling

`tooling/altera/quartus-prime-lite/` contains Dockerfiles for two Quartus
versions:

- **v18** — Quartus Prime Lite 18.1 (stable, used by current projects)
- **v25** — Quartus Prime Lite 25.1 (modern, drop-in replacement)

## Contributing

Contributions are welcome, including new projects, support for additional FPGA
boards, and improvements to the CIRCT IR suite. To add a new board, follow the
porting guide in the [Supported boards](#supported-boards) section above.

## License

[Apache License, Version 2.0](LICENSE)

You are free to use, modify, and distribute this work. Contributors grant a
royalty-free patent licence for their contributions; asserting patents against
users of this project terminates that licence.
