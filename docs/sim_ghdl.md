GHDL Simulation Guide — AXI‑Lite Backend
DexterLab Documentation Suite — 2026 Edition

This document explains how to run the AXI‑Lite backend simulation using GHDL.
The GHDL environment provides fast, pure‑VHDL simulation suitable for functional and waveform‑level validation.

1. Directory Structure
Located under:

Codice
parser_axi_lite/sim/ghdl/core/
Contains:

Makefile

tb_axi_lite.vhd

workdir/

waveform files (.ghw, .vcd, .fst)

log files

2. Requirements
GHDL (LLVM backend recommended)

GTKWave for waveform viewing

MSYS2 / MINGW64 or Linux

3. Running the Simulation
Full simulation (compile + elaborate + run)
Codice
make all
Batch simulation (no GUI)
Codice
make sim
Interactive simulation (run + open waveform)
Codice
make simwave
View waveform only
Codice
make wave
4. Debug Logging
Debug logging is controlled in:

Codice
cmd_cfg.vhd
Enable debug messages by setting:

vhdl
ENABLE_DEBUG_LOG := true;
Debug prints appear in the GHDL console output.

5. Generated Files
GHDL produces:

workdir/ — compilation artifacts

tb_axi_lite.ghw — GTKWave waveform

.vcd / .fst — optional waveform formats

sim.log — simulation log

6. Cleaning
To remove generated files:

Codice
make clean
This clears:

workdir/

waveform files

log files

7. What the Simulation Validates
The AXI‑Lite GHDL testbench validates:

AXI‑Lite handshake behavior

AW/W/B and AR/R sequencing

WSTRB propagation

parser burst expansion (multiple single‑beat ops)

error handling (alignment, slave errors, unsupported size)

atomic mode behavior

Since AXI‑Lite is single‑beat:

no burst sequencing

no WLAST/RLAST

no beat counter

no wrap boundary logic

8. Summary
GHDL provides fast, pure‑VHDL simulation for the AXI‑Lite backend.
It validates the complete AXI‑Lite execution pipeline, parser integration, and error handling.

For Vivado simulation, see sim_vivado.md.
