AXI‑Lite Backend — Documentation Overview
DexterLab Documentation Suite — 2026 Edition

This directory contains all documentation related to the DexterLab AXI‑Lite backend.
The backend translates parser commands into AXI‑Lite bus transactions and provides full support for single‑beat transfers, byte‑enable propagation, atomic sequencing, and AXI‑Lite‑compliant handshake behavior.

The documentation is modular, consistent, and designed for clarity, simulation, and integration.

1. Core Backend Documentation
Architecture
axi_lite_architecture.md  
Describes the internal structure of the AXI‑Lite backend, including the command decode unit, address handler, write/read controllers, and response pipeline.

Architecture Diagrams
axi_lite_architecture_diagrams.md  
ASCII diagrams illustrating the backend’s internal data flow, address forwarding, write/read sequencing, and response handler.

Command Mapping
axi_lite_cmd_mapping.md  
Explains how parser commands (t_cmd_out) are translated into AXI‑Lite transactions, including byte‑enable propagation and parser‑side burst expansion.

Timing & Handshake
axi_lite_timing.md  
Formal definition of AXI‑Lite handshake rules, ready/valid behavior, single‑beat sequencing, and corner‑case behavior.

Error Model
axi_lite_errors.md  
Lists backend‑specific error conditions and how they map to parser responses. Includes alignment errors, unsupported sizes, atomic mode violations, and AXI slave errors.

Integration Guide
axi_lite_integration.md  
Guidelines for integrating the backend into RAM, peripherals, SoC subsystems, and multi‑master systems. Includes arbitration rules and atomic mode behavior.

2. Simulation Documentation
GHDL Simulation
sim_ghdl.md  
Describes how to run the AXI‑Lite backend testbench using GHDL, including Makefile automation, waveform generation, and debug logging.

Vivado / XSIM Simulation
sim_vivado.md  
Explains how to run the AXI‑Lite backend testbench using Vivado XSIM, including environment setup, batch simulation, GUI usage, and directory cleanup.

3. Parser Core Dependency
The AXI‑Lite backend uses:

Parser Core Version: parser_core v1.1.0  
Fully backward‑compatible with parser_core v1.0.0.

Burst Commands (Parser‑Side)
The parser supports:

INCR bursts

FIFO bursts

WRAP bursts

These are expanded into multiple AXI‑Lite single‑beat commands before reaching the backend.

Parser documentation is located in the main parser repository.

4. Documentation Philosophy
Modular — each file covers one topic

Backend‑specific — focused exclusively on AXI‑Lite behavior

Parser‑aware — burst expansion handled at parser level

Simulation‑neutral — supports both GHDL and Vivado

Readable — diagrams, examples, and clear structure

Cross‑linked — documents reference each other for easy navigation

5. Summary
This directory contains all documentation required to understand, simulate, and integrate the AXI‑Lite backend of the DexterLab command system.
The documentation is complete, consistent, and aligned with the DexterLab 2026 architecture and parser ecosystem.
