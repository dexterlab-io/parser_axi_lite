README — GHDL Simulation (parser_axi_lite/sim/ghdl/core)
Versione corretta per AXI‑Lite
Overview
This directory contains the GHDL simulation environment for the AXI‑Lite backend of the DexterLab parser system.

The simulation validates:

the AXI‑Lite backend (cmd_axi_lite.vhd)

integration with the parser core (cmd_parser.vhd and related packages)

AXI‑Lite single‑beat write/read transactions

AXI‑Lite handshake behavior (AW, W, B, AR, R)

the complete AXI‑Lite testbench (tb_axi_lite.vhd)

This README explains how to run the simulation.
For architectural details and protocol documentation, refer to the main project documentation under docs/.

Directory Structure
File / Directory	Description
Makefile	Build, elaborate, simulate, and waveform automation
tb_axi_lite.vhd	AXI‑Lite top‑level testbench
workdir/	GHDL working directory (object files, elaboration artifacts)
wave.ghw / wave.vcd / wave.fst	Generated waveform files
README.md	This document


The Makefile automatically imports:

parser core sources from ../../../rtl/

AXI‑Lite backend sources from ../../../rtl/

testbench sources from ../../../tb/

Requirements
GHDL (LLVM backend recommended)

GTKWave (waveform viewer)

MSYS2 / MINGW64 or Linux shell

VHDL‑93 or later

Makefile Overview
The Makefile supports:

separate compilation of RTL and testbench

selectable VHDL standard (93, 93c, 2002, 2008)

selectable waveform format (ghw, vcd, fst)

batch simulation

interactive simulation with GTKWave

automatic cleanup

Default top‑level entity:

Codice
tb_axi_lite
Default waveform format:

Codice
ghw
Running the Simulation
Full simulation (compile + elaborate + run)
Codice
make all
This performs:

cleanup

RTL compilation

testbench compilation

elaboration

simulation

Batch simulation
Codice
make sim
Runs:

Codice
ghdl -r tb_axi_lite --wave=wave.ghw --stop-time=200us
(Stop time can be adjusted in the Makefile.)

Interactive simulation + waveform
Codice
make simwave
This target:

removes any previous waveform

runs the simulation with --assert-level=note

opens GTKWave automatically

Useful for debugging.

Waveform Viewing
Manual waveform viewing:

Codice
make wave
or:

Codice
gtkwave wave.ghw &
Debug Logging
Debug messages (severity note) are controlled by:

vhdl
constant ENABLE_DEBUG_LOG : boolean := false;
located in:

Codice
cmd_cfg.vhd
Debug OFF (default)
suppresses all debug prints

warnings, errors, and fatals remain active

Debug ON
Set:

vhdl
ENABLE_DEBUG_LOG := true;
Cleaning
Codice
make clean
This removes:

workdir/*.o

workdir/*.cf

waveform files

local build artifacts

Additional Documentation
For complete information about:

parser architecture

command semantics

AXI‑Lite behavior

integration guidelines

refer to the documentation in the docs/ directory of the parser_axi_lite project.

End of Document
