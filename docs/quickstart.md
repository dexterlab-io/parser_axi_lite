AXI‑Lite Backend Quickstart Guide
DexterLab Documentation Suite — 2026 Edition

This guide provides a rapid introduction to using, simulating, and integrating the AXI‑Lite backend.

1. What the Backend Does
The AXI‑Lite backend converts parser commands (t_cmd_out) into AXI‑Lite transactions:

single‑beat write

single‑beat read

byte‑enable propagation (WSTRB)

AXI‑Lite‑compliant handshake behavior

Parser Burst Expansion (Important)
The parser may issue burst commands (INCR, FIFO, WRAP), but these are expanded into multiple AXI‑Lite single‑beat commands before reaching the backend.

The AXI‑Lite backend never executes multi‑beat AXI bursts.

2. Minimal Integration
Required Signals
Connect:

t_cmd_out → backend

t_rsp_in ← backend

AXI‑Lite AW/W/B channels

AXI‑Lite AR/R channels

Clock & Reset
single synchronous clock

active‑high synchronous reset

3. Running GHDL Simulation
Inside:

Codice
parser_axi_lite/sim/ghdl/core/
Run:

Codice
make all
make sim
make simwave
make wave
4. Running Vivado Simulation
Inside:

Codice
parser_axi_lite/sim/vivado/core/
Run:

Codice
xsim_env.bat
make xsim
make xsim_gui
5. Common Debug Options
Enable debug logging in:

Codice
cmd_cfg.vhd
Set:

vhdl
ENABLE_DEBUG_LOG := true;
6. Where to Go Next
Architecture → axi_lite_architecture.md  
Diagrams → axi_lite_architecture_diagrams.md  
Command Mapping → axi_lite_cmd_mapping.md  
Timing → axi_lite_timing.md  
Errors → axi_lite_errors.md  
Integration → axi_lite_integration.md

7. Summary
This quickstart provides the essential steps to begin using and simulating the AXI‑Lite backend.

AXI‑Lite Testbench Architecture
DexterLab Documentation Suite — 2026 Edition

This document describes the structure of the AXI‑Lite backend testbench used in GHDL and Vivado simulations.

1. Testbench Components
1.1 DUT (Device Under Test)
AXI‑Lite backend

connected to AXI‑Lite slave model

connected to parser command generator

1.2 AXI‑Lite Slave Model
Implements:

AW/W/B channels

AR/R channels

single‑beat read/write behavior

error injection (SLVERR, DECERR)

1.3 RAM Model
Used for:

single‑beat writes

single‑beat reads

partial writes (WSTRB)

1.4 Peripheral Register Model
Used for:

control/status registers

deterministic address decode

optional WSTRB restrictions

1.5 Parser Command Generator
Produces:

single commands

expanded burst sequences (INCR/FIFO/WRAP → multiple single‑beat ops)

alignment tests

error tests

2. Monitors
Write Monitor
Checks:

AW/W/B sequencing

WSTRB correctness

write data integrity

Read Monitor
Checks:

AR/R sequencing

read data integrity

(No RLAST/WLAST checks — AXI‑Lite is single‑beat.)

3. Scoreboard
Tracks:

expected vs actual AXI‑Lite responses

expected vs actual read data

error conditions

4. Logging
Controlled by:

Codice
cmd_cfg.vhd
ENABLE_DEBUG_LOG := true;
Logs:

command execution

AXI‑Lite handshake

address phase

error detection

(No burst sequencing logs — AXI‑Lite is single‑beat.)

5. Summary
The testbench provides a complete environment for validating AXI‑Lite backend behavior across:

handshake rules

WSTRB propagation

parser burst expansion

error conditions

atomic mode behavior

It is simpler than the AXI‑Full testbench but maintains the same modular, readable structure.
