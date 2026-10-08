AXI‑Lite Backend Architecture
DexterLab Documentation Suite — 2026 Edition

The AXI‑Lite backend translates DexterLab parser commands into AXI‑Lite bus transactions.
It implements a single‑beat execution engine, a simple address handler, write/read channel controllers, and a response formatting pipeline.

This document describes the internal architecture of the AXI‑Lite backend and how each block contributes to AXI‑Lite protocol execution.

1. Overview
The AXI‑Lite backend receives commands from the parser core (t_cmd_out) and executes them on an AXI‑Lite bus.

Supported operations:

single‑beat write

single‑beat read

AXI‑Lite does not support:

bursts

FIFO mode

WRAP mode

multi‑beat sequencing

Parser Burst Expansion (Important)
Although AXI‑Lite does not support burst semantics, the DexterLab parser DOES support burst commands.
When a burst command (INCR, FIFO, WRAP) is issued, the parser expands it into multiple single‑beat commands, each of which is executed independently by the AXI‑Lite backend.

Example:

Codice
Parser Command:
BURST_WRITE addr=0x1000 len=4

Parser Expansion:
WRITE addr=0x1000
WRITE addr=0x1004
WRITE addr=0x1008
WRITE addr=0x100C
The AXI‑Lite backend never sees multi‑beat AXI transactions.
It processes each expanded command as a standard AXI‑Lite transfer.

The backend is fully synchronous and operates in a single clock domain.

For diagrams, refer to:

Codice
axi_lite_architecture_diagrams.md
2. Architecture Blocks
2.1 Command Decode Unit
The Command Decode Unit converts parser commands into AXI‑Lite transactions.

Responsibilities:

decode command type (read/write)

extract address and data fields

extract byte‑enable mask (WSTRB)

validate alignment

prepare AXI‑Lite channel configuration

Outputs:

address

write data

WSTRB mask

read/write mode

AXI‑Lite transaction request

Burst Expansion Note
If the parser issues a burst command:

the Command Decode Unit does not handle burst semantics

it receives only single‑beat expanded commands

burst sequencing is handled entirely by the parser

Therefore:

no burst expansion

no beat counter

no wrap boundary logic

2.2 Address Handler
Generates the address for the AXI‑Lite transaction.

AXI‑Lite rules:

one address per transaction

no incrementing

no wrapping

no FIFO semantics

Responsibilities:

forward the parser address directly

check alignment (optional)

ensure address is stable during AW/AR handshake

Features:

32‑bit address space

configurable data width

optional alignment checking

2.3 Write Channel Controller (AW / W / B)
Implements the AXI‑Lite write channel:

AWVALID / AWREADY handshake

WVALID / WREADY handshake

WSTRB propagation

BVALID / BREADY response handling

Supports:

byte‑enable writes

deterministic ordering

single‑beat write semantics

Internal components:

AW sequencer

W data multiplexer

WSTRB generator

B response decoder

No WLAST generation is required (AXI‑Lite does not support bursts).

2.4 Read Channel Controller (AR / R)
Implements the AXI‑Lite read channel:

ARVALID / ARREADY handshake

RVALID / RREADY handshake

response propagation to parser

Supports:

single‑beat read semantics

deterministic ordering

Internal components:

AR sequencer

R data capture

response formatter

No RLAST detection is required (AXI‑Lite does not support bursts).

2.5 Response Handler
Maps AXI‑Lite responses to parser response codes.

Mapping:

OKAY → success

SLVERR → backend error

DECERR → backend error

alignment errors → parser error

Responsibilities:

AXI → parser error translation

response formatting

final response delivery to parser core

AXI‑Lite has no ID fields or burst‑level response semantics.

3. Internal FSM
The backend uses a deterministic single‑beat FSM:

IDLE  
Waiting for a valid parser command.

ISSUE_AW / ISSUE_AR  
Address phase for write/read.

WRITE_DATA / READ_DATA  
Data phase for write/read.

WAIT_BRESP / WAIT_RDATA  
Response phase.

COMPLETE  
Transaction finished; response sent to parser.

FSM transitions are handshake‑driven and fully synchronous.

No multi‑beat states exist.

4. Data Path
The data path includes:

write data multiplexer

read data capture registers

WSTRB generator

address register

All logic uses registered outputs to ensure timing stability and AXI‑Lite protocol compliance.

No burst counter, wrap calculator, or beat sequencer is required.

5. Cross‑References (NEW)
This document is part of the AXI‑Lite backend documentation set:

axi_lite_architecture_diagrams.md — structural diagrams

axi_lite_cmd_mapping.md — parser → AXI‑Lite command mapping

axi_lite_timing.md — handshake and timing rules

axi_lite_errors.md — error model

axi_lite_integration.md — integration guidelines

backend_axi_lite.md — backend overview

6. Summary
The AXI‑Lite backend provides a complete, robust, and fully synchronous implementation of AXI‑Lite single‑beat behavior, tightly integrated with the DexterLab parser core.

Burst commands issued by the parser are automatically expanded into multiple single‑beat operations, ensuring full compatibility with AXI‑Lite semantics.

Its architecture is composed of modular, deterministic blocks designed for clarity, correctness, and simulation‑friendly behavior.
