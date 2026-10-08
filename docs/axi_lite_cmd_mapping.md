AXI‑Lite Command Mapping
DexterLab Documentation Suite — 2026 Edition

This document explains how DexterLab parser commands (t_cmd_out) are mapped to AXI‑Lite transactions.
It describes the translation of parser semantics into AXI‑Lite address, data, and response behavior.

1. Command Types
The AXI‑Lite backend supports the following command types:

single write

single read

AXI‑Lite does not support:

bursts

INCR mode

FIFO mode

WRAP mode

multi‑beat transfers

However, the DexterLab parser DOES support burst commands.
When a burst command is issued, the parser expands it into multiple single‑beat commands, each of which is executed independently by the AXI‑Lite backend.

Parser Burst Expansion (Important)
Example:

Codice
Parser Command:
BURST_WRITE addr=0x1000 len=4
Parser expansion:

Codice
WRITE addr=0x1000
WRITE addr=0x1004
WRITE addr=0x1008
WRITE addr=0x100C
Backend execution:

4 independent AXI‑Lite write transactions

each mapped exactly as a single‑beat AXI‑Lite write

This applies to:

INCR bursts

FIFO bursts

WRAP bursts

The AXI‑Lite backend never sees multi‑beat AXI transactions.

2. Write Command Mapping
2.1 Single Write
Mapped to:

AWVALID = 1

WVALID = 1

WSTRB = t_cmd_out.wstrb

BVALID returned by slave

Address behavior:

address remains constant

exactly one data beat

no AWLEN, no WLAST

AXI‑Lite Write Sequence
Codice
Parser Cmd
   |
   v
AWVALID ----> AWREADY
WVALID  ----> WREADY
BRESP   ----> Response Handler
3. Read Command Mapping
3.1 Single Read
Mapped to:

ARVALID = 1

RVALID returned by slave

Address behavior:

address remains constant

exactly one data beat

no ARLEN, no RLAST

AXI‑Lite Read Sequence
Codice
Parser Cmd
   |
   v
ARVALID ----> ARREADY
RVALID  ----> RREADY
RRESP   ----> Response Handler
4. Byte‑Enable Mapping
Parser byte‑enable (t_cmd_out.wstrb) maps directly to AXI‑Lite WSTRB.

Rules:

WSTRB[i] = 1 → byte written

WSTRB[i] = 0 → byte preserved

width determined by data bus width

No transformation is applied.

AXI‑Lite does not support narrow bursts or byte‑lane shifting.

5. Response Mapping
AXI‑Lite responses map to parser responses as follows:

AXI Response	Parser Response
OKAY	success
SLVERR	backend error
DECERR	backend error


Additional backend‑generated errors:

Backend Error	Condition
alignment error	misaligned address or size


AXI‑Lite does not generate:

wrap boundary errors

invalid burst errors

multi‑beat errors

These are AXI‑Full‑specific.

6. Atomic Mode
If the parser sets:

Codice
cmd_atomic = 1
the arbiter ensures:

no other master can interleave transactions

AXI‑Lite backend executes the command as an atomic sequence

AXI ordering rules are preserved

Atomic mode does not change AXI‑Lite mapping; it changes scheduling, not protocol behavior.

Since AXI‑Lite is single‑beat:

atomic sequences are simply uninterrupted sequences of single transfers

7. Cross‑References
This document is part of the AXI‑Lite backend documentation set:

axi_lite_architecture.md — backend architecture

axi_lite_architecture_diagrams.md — structural diagrams

axi_lite_timing.md — handshake and timing rules

axi_lite_errors.md — error model

axi_lite_integration.md — integration guidelines

8. Summary
The AXI‑Lite backend provides a deterministic and protocol‑accurate mapping from parser commands to AXI‑Lite transactions.
Burst commands issued by the parser are automatically expanded into multiple single‑beat operations, ensuring full compatibility with AXI‑Lite semantics.
