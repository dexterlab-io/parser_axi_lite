AXI‑Lite Backend Overview
DexterLab Documentation Suite — 2026 Edition

The AXI‑Lite backend is responsible for translating DexterLab parser commands into AXI‑Lite bus transactions.
It implements a single‑beat execution engine, a simple address handler, write/read channel controllers, and a response handling pipeline.

This document provides a high‑level overview of backend behavior, supported features, and design goals.

1. Purpose
The AXI‑Lite backend enables the DexterLab command system to interact with AXI‑Lite peripherals, RAM blocks, and SoC subsystems.

Supported operations:

single‑beat write

single‑beat read

byte‑enable propagation (WSTRB)

AXI‑Lite‑compliant handshake behavior

AXI‑Lite does not support:

bursts

INCR mode

FIFO mode

WRAP mode

multi‑beat sequencing

Parser Burst Expansion (Important)
Although AXI‑Lite does not support burst semantics, the DexterLab parser DOES support burst commands.
When a burst command (INCR, FIFO, WRAP) is issued, the parser expands it into multiple single‑beat commands, each executed independently by the AXI‑Lite backend.

Design goals:

fully synchronous execution

deterministic sequencing

protocol‑accurate AXI‑Lite behavior

clean integration with parser core and SoC subsystems

2. Supported AXI‑Lite Features
2.1 Write Channel (AW / W / B)
AWVALID / AWREADY handshake

WVALID / WREADY handshake

WSTRB propagation

BVALID / BREADY response handling

deterministic single‑beat write semantics

2.2 Read Channel (AR / R)
ARVALID / ARREADY handshake

RVALID / RREADY handshake

read data forwarding

deterministic single‑beat read semantics

2.3 Single‑Beat Transfers
AXI‑Lite supports only:

SINGLE transfers

no burst length

no WLAST / RLAST

no address incrementing

no wrap boundary enforcement

3. Parser Integration
The backend receives commands from the parser core (t_cmd_out) and returns responses through t_rsp_in.

Supported fields:

address

write data

byte‑enable mask (wstrb)

atomic flag

command ID

Burst Commands (Parser‑Side)
If the parser receives:

INCR burst

FIFO burst

WRAP burst

it expands them into multiple AXI‑Lite single‑beat commands.

Version compatibility:

Parser Core Version: parser_core v1.1.0 (2026 release)

Fully backward‑compatible with parser_core v1.0.0

4. Internal Architecture
The backend contains:

Command Decode Unit
Decodes parser commands and prepares AXI‑Lite transactions.

Address Handler
Forwards the parser address directly (single‑beat only).

Write Channel Controller
Drives AW/W/B channels and propagates WSTRB.

Read Channel Controller
Drives AR/R channels and captures read data.

Response Handler
Maps AXI‑Lite responses to parser response codes.

WSTRB Generator
Propagates byte‑enable semantics.

All logic is synchronous and handshake‑driven.

For diagrams, refer to:

Codice
axi_lite_architecture_diagrams.md
5. Error Handling
The backend detects:

alignment errors

unsupported sizes

AXI slave errors (SLVERR, DECERR)

atomic mode violations

Burst‑related errors (burst length, wrap boundary, FIFO mode) are handled by the parser, not by the AXI‑Lite backend.

Errors are mapped to parser response codes as documented in:

Codice
axi_lite_errors.md
6. Simulation Support
Two simulation environments are provided:

6.1 GHDL
fast, pure VHDL simulation

Makefile automation

waveform generation (ghw, vcd, fst)

debug logging support

6.2 Vivado XSIM
waveform‑level AXI‑Lite simulation

xvhdl/xelab/xsim flow

batch and GUI simulation

waveform database (.wdb)

Both environments validate:

AXI‑Lite handshake behavior

parser integration

WSTRB propagation

atomic mode behavior

7. Integration Guidelines
The backend integrates cleanly into AXI‑Lite‑based SoC designs.

Key requirements:

single synchronous clock domain

AXI‑Lite‑compliant slave

correct handling of WSTRB

proper arbitration for multi‑master systems

atomic mode support in arbiter

For detailed integration rules, refer to:

Codice
axi_lite_integration.md
8. Cross‑References (NEW)
This document is part of the AXI‑Lite backend documentation set:

axi_lite_architecture.md

axi_lite_architecture_diagrams.md

axi_lite_cmd_mapping.md

axi_lite_timing.md

axi_lite_errors.md

axi_lite_integration.md

9. Summary
The AXI‑Lite backend provides a complete, robust, and AXI‑Lite‑compliant execution engine for DexterLab parser commands.
It is suitable for RAM, peripherals, multi‑master systems, and SoC‑level integration, offering deterministic behavior and full protocol compliance.

Burst commands issued by the parser are expanded before reaching the backend, ensuring full compatibility with AXI‑Lite semantics.
