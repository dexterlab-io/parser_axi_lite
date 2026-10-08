📘 DexterLab AXI‑Lite Backend Documentation
Directory: parser_axi_lite/docs/  
DexterLab Documentation Suite — 2026 Edition

This directory contains all documentation related to the AXI‑Lite backend of the DexterLab command system.
It describes how parser commands are translated into AXI‑Lite bus transactions, how single‑beat semantics are handled, how the backend integrates with the parser core, and how to simulate and validate the design.

The documentation is modular, readable, and structured so each file can be consulted independently.

1. Core Backend Documentation
AXI‑Lite Backend Overview
backend_axi_lite.md  
High‑level description of the backend, supported AXI‑Lite features, parser integration, error handling, and simulation support.
Includes the important note on parser‑side burst expansion.

AXI‑Lite Backend Architecture
axi_lite_architecture.md  
Detailed description of the backend’s internal architecture, including the command decode unit, address handler, write/read controllers, and response pipeline.

Architecture Diagrams
axi_lite_architecture_diagrams.md  
ASCII diagrams illustrating the backend’s internal data flow, address forwarding, write/read sequencing, and response handler.

AXI‑Lite Command Mapping
axi_lite_cmd_mapping.md  
Explains how parser commands (t_cmd_out) are translated into AXI‑Lite transactions, including byte‑enable propagation and parser burst expansion.

AXI‑Lite Timing & Handshake Rules
axi_lite_timing.md  
Formal definition of AXI‑Lite handshake behavior (AW/W/B/AR/R), ready/valid rules, single‑beat sequencing, and corner‑case timing.

AXI‑Lite Error Model
axi_lite_errors.md  
Lists backend‑specific error conditions (alignment, unsupported size, atomic violations, AXI slave errors) and describes how they map to parser response codes.

AXI‑Lite Integration Guide
axi_lite_integration.md  
Guidelines for integrating the backend into RAM, peripherals, SoC subsystems, and multi‑master environments. Includes arbitration rules and atomic mode behavior.

2. Simulation Documentation
GHDL Simulation
sim_ghdl.md  
Describes how to run the AXI‑Lite backend testbench using GHDL, including Makefile usage, waveform generation, debug logging, and directory structure.

Vivado / XSIM Simulation
sim_vivado.md  
Explains how to run the AXI‑Lite backend testbench using Vivado XSIM, including environment setup, compilation, elaboration, batch simulation, GUI usage, and cleanup.

Both simulation environments validate:

AXI‑Lite handshake behavior

write/read channel correctness

parser integration

response generation

atomic mode sequencing

3. Parser Core Dependency
The AXI‑Lite backend depends on the DexterLab parser core.

Parser Core Version: parser_core v1.1.0  
Fully backward‑compatible with parser_core v1.0.0.

Burst Commands (Parser‑Side)
The parser supports:

INCR bursts

FIFO bursts

WRAP bursts

These are expanded into multiple AXI‑Lite single‑beat commands before reaching the backend.

The parser core is not duplicated inside this repository.
It is included as a dependency and referenced by the simulation and backend RTL.

For parser documentation, refer to the main parser repository.

4. Documentation Philosophy
Modular — each file covers one topic

Backend‑specific — focused exclusively on AXI‑Lite behavior

Parser‑aware — burst expansion handled upstream

Simulation‑neutral — supports GHDL, Vivado, and professional simulators

Readable — diagrams, examples, and clear structure

Cross‑linked — documents reference each other for easy navigation

2026‑aligned — consistent with DexterLab documentation standards

5. How to Navigate
If you are new to the AXI‑Lite backend:

Start with backend_axi_lite.md

Continue with axi_lite_architecture.md

View diagrams in axi_lite_architecture_diagrams.md

Read axi_lite_cmd_mapping.md for command semantics

Study axi_lite_timing.md for handshake rules

Validate your integration using sim_ghdl.md or sim_vivado.md

If you are integrating hardware:

Read axi_lite_integration.md

Review axi_lite_errors.md

Consult parser documentation for command semantics

6. Summary
The docs/ directory contains:

complete AXI‑Lite backend architecture

command mapping and timing rules

backend‑specific error model

integration guidelines

GHDL and Vivado simulation documentation

reference to the parser core version used

This README serves as the entry point for navigating all AXI‑Lite backend documentation.
