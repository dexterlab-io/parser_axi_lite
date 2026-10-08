Vivado XSIM Simulation Guide — AXI‑Lite Backend
DexterLab Documentation Suite — 2026 Edition

This document explains how to run the AXI‑Lite backend simulation using Vivado XSIM.
XSIM provides waveform‑level AXI‑Lite simulation with full GUI support.

1. Directory Structure
Located under:

Codice
parser_axi_lite/sim/vivado/core/
Contains:

Makefile

xsim_env.bat

stop_200us.tcl

log files

waveform database (.wdb)

2. Requirements
Windows 10/11

Vivado 2025.1

settings64.bat available in the Vivado installation directory

3. Environment Setup
Before running any simulation, activate the Vivado environment:

Codice
xsim_env.bat
This loads settings64.bat and prepares the Vivado toolchain (xvhdl, xelab, xsim).

4. Running the Simulation
Full simulation (compile + elaborate + run)
Codice
make xsim
GUI simulation
Codice
make xsim_gui
or manually:

Codice
xsim tb_axi_lite_sim --gui
5. Debug Logging
Debug logging is controlled in:

Codice
cmd_cfg.vhd
Enable debug messages by setting:

vhdl
ENABLE_DEBUG_LOG := true;
Debug prints appear in the XSIM console output.

6. Generated Files
Vivado produces:

xsim.dir/ — XSIM working directory

tb_axi_lite_sim.wdb — waveform database

.log, .jou — log files

.pb — elaboration database

7. Cleaning
To remove generated files:

Codice
make clean
This clears:

.Xil/

xsim.dir/

.log, .jou, .pb, .wdb

8. What the Simulation Validates
XSIM validates:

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

9. Summary
Vivado XSIM provides waveform‑level AXI‑Lite simulation with full GUI support.
It validates the complete AXI‑Lite execution pipeline, parser integration, and error handling.

For GHDL simulation, see sim_ghdl.md.
