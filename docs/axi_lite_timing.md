AXI‑Lite Timing and Handshake Rules
DexterLab Documentation Suite — 2026 Edition

This document defines the timing and handshake behavior of the AXI‑Lite backend.
It describes how the backend drives and responds to AXI‑Lite signals, ensuring protocol‑compliant single‑beat execution and deterministic behavior.

AXI‑Lite is a non‑bursting, single‑beat subset of AXI.
All burst‑related timing rules from AXI‑Full do not apply.

1. Write Address Channel (AW)
1.1 Handshake Rules
AWVALID is asserted when the backend has a valid write address.
AWREADY must be high before AWVALID can be deasserted.

Handshake completes when:

Codice
AWVALID = 1 and AWREADY = 1
1.2 Timing Requirements
AWADDR must remain stable while AWVALID = 1.

AXI‑Lite has no AWLEN, AWSIZE, AWBURST fields.

Address phase always precedes the write data phase.

2. Write Data Channel (W)
2.1 Handshake Rules
WVALID is asserted when write data is ready.
WREADY must be high before WVALID can be deasserted.

Handshake completes when:

Codice
WVALID = 1 and WREADY = 1
2.2 Timing Requirements
WDATA must remain stable while WVALID = 1.

WSTRB must remain stable during the handshake.

AXI‑Lite has no WLAST (single‑beat only).

3. Write Response Channel (B)
3.1 Handshake Rules
BVALID is asserted by the AXI‑Lite slave.
BREADY is asserted by the backend when ready to accept the response.

Handshake completes when:

Codice
BVALID = 1 and BREADY = 1
3.2 Timing Requirements
BRESP must remain stable while BVALID = 1.

Response is forwarded to the parser through the Response Handler.

4. Read Address Channel (AR)
4.1 Handshake Rules
ARVALID is asserted when the backend has a valid read address.
ARREADY must be high before ARVALID can be deasserted.

Handshake completes when:

Codice
ARVALID = 1 and ARREADY = 1
4.2 Timing Requirements
ARADDR must remain stable while ARVALID = 1.

AXI‑Lite has no ARLEN, ARSIZE, ARBURST fields.

Address phase always precedes the read data phase.

5. Read Data Channel (R)
5.1 Handshake Rules
RVALID is asserted by the AXI‑Lite slave.
RREADY is asserted by the backend when ready to accept data.

Handshake completes when:

Codice
RVALID = 1 and RREADY = 1
5.2 Timing Requirements
RDATA must remain stable while RVALID = 1.

AXI‑Lite has no RLAST (single‑beat only).

6. Single‑Beat Sequencing
The backend ensures:

correct ordering of AW → W → B

correct ordering of AR → R

stable address and data during VALID

deterministic response timing

Important Note: Parser Burst Expansion
If the parser issues a burst command (INCR, FIFO, WRAP):

the parser expands it into multiple single‑beat AXI‑Lite commands

the backend executes each expanded command independently

AXI‑Lite timing remains strictly single‑beat

No burst sequencing exists inside the AXI‑Lite backend.

7. Corner Cases (AXI‑Lite)
7.1 Backpressure
If the slave deasserts WREADY or RREADY:

backend stalls

address and data remain stable

timing remains AXI‑Lite‑compliant

7.2 Misaligned Address
If address violates AXI‑Lite alignment:

backend rejects command

parser receives ERR_ALIGN

7.3 Slave Errors
If the slave returns SLVERR or DECERR:

backend maps error to ERR_BACKEND

timing remains valid

7.4 Atomic Mode
If cmd_atomic = 1:

arbiter must prevent interleaving

backend executes commands without interruption

AXI‑Lite timing remains unchanged (single‑beat)

8. Cross‑References
This document is part of the AXI‑Lite backend documentation set:

axi_lite_architecture.md

axi_lite_architecture_diagrams.md

axi_lite_cmd_mapping.md

axi_lite_errors.md

axi_lite_integration.md

backend_axi_lite.md

9. Summary
The AXI‑Lite backend strictly follows AXI‑Lite handshake rules and ensures correct timing for all single‑beat transactions.
All address, data, and response phases are fully synchronous and handshake‑driven, guaranteeing deterministic and protocol‑compliant behavior.
