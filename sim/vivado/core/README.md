Vivado XSIM Simulation Guide — AXI‑Lite Backend
DexterLab Documentation Suite — 2026 Edition

This document explains how to run the AXI‑Lite backend simulation using Vivado XSIM.
XSIM provides waveform‑level AXI simulation with full GUI support.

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

README.md (this document)

The Makefile automatically imports:

parser core sources from ../../../rtl/

AXI‑Lite backend sources from ../../../rtl/

testbench sources from ../../../tb/

2. Requirements
Windows 10/11

Vivado 2025.1

settings64.bat available in the Vivado installation directory

3. Environment Setup
Before running any simulation, activate the Vivado environment:

Codice
xsim_env.bat
This loads settings64.bat and prepares the Vivado toolchain:

xvhdl

xelab

xsim

4. Running the Simulation
Full simulation (compile + elaborate + run)
Codice
make xsim
This performs:

cleanup

RTL compilation

testbench compilation

elaboration

simulation

GUI simulation
Codice
make xsim_gui
or manually:

Codice
xsim tb_axi_lite_sim --gui
This opens the XSIM waveform viewer.

5. Debug Logging
Debug messages (severity note) are controlled in:

Codice
cmd_cfg.vhd
Enable debug logging by setting:

vhdl
ENABLE_DEBUG_LOG := true;
Debug prints appear in the XSIM console output.

6. Generated Files
Vivado produces:

xsim.dir/ — XSIM working directory

tb_axi_lite_sim.wdb — waveform database

.log, .jou — log files

.pb — elaboration database

.Xil/ — Vivado internal cache

7. Cleaning
To remove generated files:

Codice
make clean
This clears:

.Xil/

xsim.dir/

.log, .jou, .pb, .wdb

8. Summary
Vivado XSIM provides waveform‑level AXI‑Lite simulation with full GUI support.
It validates:

AXI‑Lite write/read channel correctness

ready/valid handshake behavior

parser integration

single‑beat transaction timing

For GHDL simulation, see sim_ghdl.md.

End of Document
