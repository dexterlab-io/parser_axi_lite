AXI‑Lite Backend Architecture Diagrams
DexterLab Documentation Suite — 2026 Edition

This document provides ASCII diagrams illustrating the internal structure and data flow of the AXI‑Lite backend.
It complements the architectural description in:

axi_lite_architecture.md

backend_axi_lite.md

axi_lite_timing.md

axi_lite_cmd_mapping.md

AXI‑Lite is a single‑beat, non‑bursting protocol.
The diagrams reflect this simplified behavior.

1. Top‑Level Architecture
Codice
+---------------------------------------------------------------+
|                        AXI-Lite Backend                       |
+---------------------------------------------------------------+
|                                                               |
|  +-------------------+     +-------------------------------+  |
|  | Command Decode    | --> | Address Handler               |  |
|  | Unit              |     | (Single-beat)                 |  |
|  +-------------------+     +-------------------------------+  |
|            |                                 |               |
|            v                                 v               |
|  +-------------------+     +-------------------------------+  |
|  | Write Controller  | --> | Read Controller               |  |
|  | (AW/W/B)          |     | (AR/R)                        |  |
|  +-------------------+     +-------------------------------+  |
|            |                                 |               |
|            v                                 v               |
|                     +-------------------------+               |
|                     | Response Handler        |               |
|                     +-------------------------+               |
|                                                               |
+---------------------------------------------------------------+
2. Write Channel Flow (AW / W / B)
Codice
Parser Cmd
    |
    v
+------------------+
| Command Decode   |
+------------------+
    |
    v
+------------------+      +------------------+
| AW Controller    | ---> | W Controller     |
+------------------+      +------------------+
    |
    v
+------------------+
| B Response Logic |
+------------------+
Notes:
AW generates address only (no burst length, no burst type).

W handles single-beat write, propagating WSTRB.

B collects BRESP and maps it to parser response codes.

No WLAST generation (AXI‑Lite does not support bursts).

3. Read Channel Flow (AR / R)
Codice
Parser Cmd
    |
    v
+------------------+
| Command Decode   |
+------------------+
    |
    v
+------------------+
| AR Controller    |
+------------------+
    |
    v
+------------------+
| R Controller     |
+------------------+
    |
    v
+------------------+
| Response Handler |
+------------------+
Notes:
AR generates address only (single-beat).

R returns one data beat and RRESP.

No RLAST detection (AXI‑Lite does not support bursts).

4. Address Handling (Single‑Beat)
Codice
Initial Address
    |
    v
+------------------+
| Address Handler  |
+------------------+
    |
    v
Address forwarded directly
(no increment, no wrap, no FIFO)
Notes:
AXI‑Lite uses one address per transaction.

No incrementing, wrapping, or beat counting.

Alignment checking is optional.

5. Internal Structure (Simplified)
Codice
+---------------------------------------------------+
|                 AXI-Lite Engine                   |
+---------------------------------------------------+
|  Command Decode                                   |
|  Address Register                                 |
|  WSTRB Generator                                  |
|  Write Controller (AW/W/B)                        |
|  Read Controller (AR/R)                           |
|  Response Formatter                               |
+---------------------------------------------------+
Notes:
No burst engine.

No wrap boundary calculator.

No beat counter.

No multi-beat sequencing.

6. Response Handler Pipeline
Codice
+---------------------------+
| AXI Response (BRESP/RRESP)|
+---------------------------+
              |
              v
+---------------------------+
| Error Decoder             |
+---------------------------+
              |
              v
+---------------------------+
| Parser Response Formatter |
+---------------------------+
              |
              v
+---------------------------+
| Output to Parser Core     |
+---------------------------+
Notes:
AXI errors are mapped to parser error codes.

Response formatting ensures consistent command‑response semantics.

No burst‑level response aggregation.

7. Signal‑Level Notes
Detailed signal timing and handshake rules are documented in:

axi_lite_timing.md

axi_lite_cmd_mapping.md

This diagram document focuses on structural flow, not signal‑level detail.

8. Summary
These diagrams illustrate the internal structure and data flow of the AXI‑Lite backend, including:

command decoding

address handling

write/read channel controllers

response handling pipeline

They complement the architectural, timing, and integration documents in the AXI‑Lite backend documentation set.
