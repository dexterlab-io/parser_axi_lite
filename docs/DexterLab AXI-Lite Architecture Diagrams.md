# DexterLab AXI-Lite Architecture Diagrams

Version: 1.1.0

This document provides ASCII diagrams illustrating the internal structure and data flow of the DexterLab AXI-Lite backend.

It complements:

```text
DexterLab AXI-Lite Architecture.md

DexterLab AXI-Lite Backend.md

DexterLab AXI-Lite Timing Specification.md

DexterLab AXI-Lite Command Mapping.md
```

Although AXI-Lite is a single-beat protocol, the AXI-Lite backend supports the complete DexterLab command set by converting multibeat commands into deterministic sequences of AXI-Lite single-beat transactions.

The diagrams reflect this behavior.

---

# 1. Top-Level Architecture

```text
+------------------------------------------------------------------+
|                         AXI-Lite Backend                         |
+------------------------------------------------------------------+
|                                                                  |
|  +-------------------+                                           |
|  | Command Decode    |                                           |
|  +-------------------+                                           |
|            |                                                     |
|            v                                                     |
|  +-------------------+                                           |
|  | Command           |                                           |
|  | Sequencer         |                                           |
|  +-------------------+                                           |
|            |                                                     |
|            v                                                     |
|  +-------------------+                                           |
|  | Address           |                                           |
|  | Generator         |                                           |
|  +-------------------+                                           |
|            |                                                     |
|    +-------+-------+                                             |
|    |               |                                             |
|    v               v                                             |
| +---------+   +---------+                                        |
| | Write   |   | Read    |                                        |
| | Engine  |   | Engine  |                                        |
| +---------+   +---------+                                        |
|    |               |                                             |
|    +-------+-------+                                             |
|            |                                                     |
|            v                                                     |
|  +-------------------+                                           |
|  | Response Handler  |                                           |
|  +-------------------+                                           |
|                                                                  |
+------------------------------------------------------------------+
```

---

# 2. Command Sequencing Flow

The AXI-Lite backend supports the complete DexterLab command set.

```text
BURST_READ
BURST_WRITE

FIFO_READ
FIFO_WRITE

WRAP_READ
WRAP_WRITE
```

Execution flow:

```text
Command
    |
    v
+------------------+
| Command Decode   |
+------------------+
    |
    v
+------------------+
| Sequencer        |
+------------------+
    |
    v
Generate Beat N
    |
    v
AXI-Lite Transfer
    |
    v
Generate Beat N+1
    |
    v
...
    |
    v
rsp_end_cmd
```

---

# 3. Write Path

```text
Command
    |
    v
+------------------+
| Command Decode   |
+------------------+
    |
    v
+------------------+
| Sequencer        |
+------------------+
    |
    v
+------------------+
| Address Gen      |
+------------------+
    |
    v
+------------------+
| AW Controller    |
+------------------+
    |
    v
+------------------+
| W Controller     |
+------------------+
    |
    v
+------------------+
| BRESP Handler    |
+------------------+
    |
    v
+------------------+
| Response Handler |
+------------------+
```

Notes:

- Each beat is executed as an independent AXI-Lite write.
- WSTRB is propagated unchanged.
- The sequencer controls command completion.
- AXI-Lite never generates WLAST.

---

# 4. Read Path

```text
Command
    |
    v
+------------------+
| Command Decode   |
+------------------+
    |
    v
+------------------+
| Sequencer        |
+------------------+
    |
    v
+------------------+
| Address Gen      |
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
```

Notes:

- Each beat becomes a separate AXI-Lite read.
- Read responses are collected sequentially.
- AXI-Lite never generates RLAST.
- Completion is determined by the sequencer.

---

# 5. Address Generation

The Address Generator preserves DexterLab command semantics.

---

## BURST Commands

```text
Base Address
      |
      v

Addr + 0*Size

Addr + **Size

Addr + 2*Size

Addr + N*Size
```

---

## FIFO Commands

```text
Base Address
      |
      v

Addr

Addr

Addr

Addr
```

Address remains constant.

---

## WRAP Commands

```text
Wrap Boundary
       |
       v

Addr 0

Addr 1

Addr 2

...

Wrap

Addr 0
```

The generated addresses follow DexterLab WRAP semantics while remaining AXI-Lite single-beat accesses.

---

# 6. Internal Execution Model

```text
+------------------------------------------------------+
|                 AXI-Lite Execution Engine            |
+------------------------------------------------------+
|                                                      |
|  Command Decode                                      |
|  Command Sequencer                                   |
|  Beat Counter                                        |
|  Address Generator                                   |
|  Write Engine (AW/W/B)                               |
|  Read Engine (AR/R)                                  |
|  WSTRB Handler                                       |
|  Response Handler                                    |
|                                                      |
+------------------------------------------------------+
```

Key observations:

- AXI-Lite remains single-beat.
- Sequencing occurs inside the backend.
- Address generation preserves command semantics.
- Beat completion is tracked internally.

---

# 7. Response Pipeline

```text
AXI Response
(BRESP / RRESP)
        |
        v
+-------------------------+
| Error Decoder           |
+-------------------------+
        |
        v
+-------------------------+
| Response Formatter      |
+-------------------------+
        |
        v
+-------------------------+
| Command Tracking        |
+-------------------------+
        |
        v
+-------------------------+
| rsp_valid              |
| rsp_err_valid          |
| rsp_end_cmd            |
+-------------------------+
```

The Response Handler:

- Processes AXI responses
- Generates DexterLab responses
- Tracks command completion
- Generates `rsp_end_cmd`

---

# 8. Command Completion Flow

```text
Beat 0 Complete
        |
        v
Beat Counter++
        |
        v
Beat 1 Complete
        |
        v
Beat Counter++
        |
        v
...
        |
        v
Last Beat Complete
        |
        v
rsp_end_cmd
```

Commands are not considered complete until:

```text
rsp_end_cmd
```

has been generated.

---

# 9. Architecture Context

The backend operates within the standard DexterLab architecture:

```text
Parser / Master
        |
        v
     Arbiter
        |
        v
 AXI-Lite Backend
        |
        v
    AXI-Lite Bus
```

Command semantics remain defined by the DexterLab architecture.

Protocol execution is performed by the AXI-Lite backend.

---

# 10. Related Documentation

For additional information see:

```text
DexterLab AXI-Lite Backend.md

DexterLab AXI-Lite Architecture.md

DexterLab AXI-Lite Command Mapping.md

DexterLab AXI-Lite Timing Specification.md

DexterLab AXI-Lite Error Model.md

DexterLab AXI-Lite Integration Guide.md
```

---

# 11. Summary

These diagrams illustrate the AXI-Lite backend architecture including:

```text
Command Decode

Command Sequencing

Address Generation

Read Engine

Write Engine

Response Handling

Command Completion
```

while preserving compatibility with the complete DexterLab command architecture through deterministic AXI-Lite transaction sequencing.

---

# End of Document
