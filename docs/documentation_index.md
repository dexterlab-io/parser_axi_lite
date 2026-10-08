AXI‑Lite Backend — Documentation Index
DexterLab Documentation Suite — 2026 Edition

This index provides a complete overview of all documentation files related to the AXI‑Lite backend.

1. Core Backend Documentation
Backend Overview
backend_axi_lite.md  
High‑level description of backend features, architecture, parser integration, and simulation support.
Includes the important note on parser burst expansion.

Architecture
axi_lite_architecture.md  
Detailed description of internal backend structure: command decode unit, address handler, controllers, response handler.

Architecture Diagrams
axi_lite_architecture_diagrams.md  
ASCII diagrams illustrating backend data flow, address handling, write/read sequencing, and response pipeline.

Command Mapping
axi_lite_cmd_mapping.md  
Parser command → AXI‑Lite transaction mapping, including burst expansion rules, byte‑enable propagation, and response mapping.

Timing & Handshake
axi_lite_timing.md  
Formal AXI‑Lite handshake rules, ready/valid behavior, single‑beat sequencing, and corner cases.

Error Model
axi_lite_errors.md  
Backend‑specific error conditions and parser response mapping.
Includes parser‑side burst validation errors.

Integration Guide
axi_lite_integration.md  
Guidelines for integrating the backend into RAM, peripherals, SoC subsystems, and multi‑master systems.

2. Simulation Documentation
GHDL Simulation
sim_ghdl.md  
Fast, pure‑VHDL simulation environment.

Vivado / XSIM Simulation
sim_vivado.md  
Waveform‑level AXI‑Lite simulation with GUI support.

3. Additional Documentation
Testbench Architecture
testbench_architecture.md  
Structure of the AXI‑Lite backend testbench, including monitors, slave models, RAM models, and sequencing.

Quickstart Guide
quickstart.md  
Rapid introduction to backend usage, simulation, and integration.

Address Map
address_map.md  
Recommended address map structure for RAM and peripherals in AXI‑Lite systems.

Arbiter Specification
arbiter_specification.md  
Rules for multi‑master arbitration and atomic command handling in AXI‑Lite systems.

4. Parser Dependency
Parser Core Version: parser_core v1.1.0  
Fully backward‑compatible with parser_core v1.0.0.

The parser handles burst expansion before commands reach the AXI‑Lite backend.

5. Summary
This index provides a complete map of all AXI‑Lite backend documentation files.
It mirrors the AXI‑Full documentation structure while reflecting the simplified, single‑beat nature of AXI‑Lite.
