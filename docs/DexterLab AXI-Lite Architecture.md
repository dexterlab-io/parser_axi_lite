# DexterLab AXI-Lite Architecture

Version: 1.2.0

This document describes the internal architecture of the DexterLab AXI-Lite backend.

The AXI-Lite backend translates protocol-independent DexterLab commands into AXI-Lite bus transactions while preserving the command semantics defined by the DexterLab architecture.

Although AXI-Lite is a single-beat protocol, the backend supports the complete DexterLab command set by internally converting multibeat commands into deterministic sequences of AXI-Lite single-beat accesses.

Version 1.2.0 preserves the established AXI-Lite execution architecture while maintaining compatibility with the current DexterLab Parser ecosystem.

The backend is fully synchronous and operates within a single clock domain.

For architecture diagrams, refer to:

```text
DexterLab AXI-Lite Architecture Diagrams.md
```

---

# 1. Overview

The AXI-Lite backend receives commands through the standard DexterLab command interface:

```text
t_cmd_out
```

and executes them on an AXI-Lite bus.

The backend supports:

```text
READ
WRITE
CHECK

BURST_READ
BURST_WRITE
BURST_CHECK

FIFO_READ
FIFO_WRITE
FIFO_CHECK

WRAP_READ
WRAP_WRITE
WRAP_CHECK

WSTRB Operations
```

The supported feature set is unchanged from previous releases and remains fully compatible with the standardized DexterLab command model.

Although AXI-Lite does not support native burst transactions, the backend preserves full compatibility with the DexterLab command architecture.

---

# 2. Architecture Context

The AXI-Lite backend operates within the standard DexterLab architecture:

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

Protocol execution is implemented entirely by the AXI-Lite backend.

---

# 3. AXI-Lite Sequencing Model

AXI-Lite supports only single-beat transactions.

To preserve compatibility with the complete DexterLab command set, the backend internally sequences multibeat commands.

Example:

```text
BURST_WRITE

Address = 0x1000

Length  = 4
```

becomes:

```text
WRITE 0x1000

WRITE 0x1004

WRITE 0x1008

WRITE 0x100C
```

at the AXI-Lite interface.

From the parser perspective:

```text
One BURST_WRITE Command
```

From the AXI-Lite bus perspective:

```text
Four Independent AXI-Lite Writes
```

Command semantics remain unchanged.

---

# 4. Architecture Blocks

The backend is composed of several cooperating blocks.

---

# 4.1 Command Decode Unit

The Command Decode Unit interprets incoming commands.

Responsibilities:

```text
Decode Command Type

Extract Address Information

Extract Data Information

Extract WSTRB Information

Extract Command Attributes

Configure Execution Engine
```

Outputs:

```text
Read / Write Mode

Address Information

WSTRB Information

Command Attributes

Execution Request
```

---

# 4.2 Command Sequencer

The Command Sequencer manages multibeat command execution.

Responsibilities:

```text
Command Decomposition

Beat Tracking

Execution Ordering

Completion Detection
```

Supported command classes:

```text
BURST

FIFO

WRAP
```

The sequencer ensures that all generated AXI-Lite accesses execute in the correct order.

---

# 4.3 Beat Counter

The Beat Counter tracks command progress.

Responsibilities:

```text
Current Beat

Remaining Beats

Final Beat Detection

Completion Generation
```

Used by:

```text
BURST Commands

FIFO Commands

WRAP Commands
```

Single-beat commands complete immediately.

---

# 4.4 Address Generator

The Address Generator computes the address for each generated AXI-Lite access.

---

## INCR Commands

Example:

```text
Addr + 0*Size

Addr + 1*Size

Addr + 2*Size

Addr + N*Size
```

---

## FIFO Commands

Example:

```text
Addr

Addr

Addr

Addr
```

Address remains constant.

---

## WRAP Commands

Example:

```text
Addr 0

Addr 1

Addr 2

Wrap

Addr 0
```

Address generation follows DexterLab WRAP semantics while still producing AXI-Lite single-beat transfers.

---

# 4.5 Write Controller

The Write Controller implements AXI-Lite write transactions.

Channels:

```text
AW

W

B
```

Responsibilities:

```text
AWVALID / AWREADY Handshake

WVALID / WREADY Handshake

WSTRB Propagation

BRESP Processing
```

Features:

```text
Single-Beat AXI-Lite Writes

Deterministic Ordering

Protocol Compliance
```

Since AXI-Lite is single-beat:

```text
No AWLEN

No WLAST
```

are required.

---

# 4.6 Read Controller

The Read Controller implements AXI-Lite read transactions.

Channels:

```text
AR

R
```

Responsibilities:

```text
ARVALID / ARREADY Handshake

RVALID / RREADY Handshake

Read Data Capture

Response Processing
```

Features:

```text
Single-Beat AXI-Lite Reads

Deterministic Ordering

Protocol Compliance
```

Since AXI-Lite is single-beat:

```text
No ARLEN

No RLAST
```

are required.

---

# 4.7 WSTRB Handler

The WSTRB Handler preserves byte-enable semantics.

Source:

```text
cmd_wstrb
```

Destination:

```text
WSTRB
```

Responsibilities:

```text
Byte Enable Propagation

Partial Write Support

Mask Validation
```

No transformation is normally required.

---

# 4.8 Response Handler

The Response Handler converts AXI-Lite responses into standardized DexterLab responses.

Supported responses:

```text
OKAY

SLVERR

DECERR
```

Responsibilities:

```text
AXI Response Processing

Error Translation

Response Formatting

Command Completion Generation
```

Outputs:

```text
rsp_valid

rsp_data

rsp_err_valid

rsp_err_code

rsp_err_addr

rsp_err_beat

rsp_err_id

rsp_end_cmd
```

---

# 5. Internal FSM

The backend uses a deterministic execution FSM.

Typical execution flow:

```text
IDLE

↓

DECODE

↓

GENERATE_BEAT

↓

ISSUE_WRITE
or
ISSUE_READ

↓

WAIT_RESPONSE

↓

NEXT_BEAT

↓

COMPLETE
```

FSM transitions are entirely handshake-driven.

---

# 6. Data Path

The primary data path contains:

```text
Command Decode

Command Sequencer

Beat Counter

Address Generator

Write Controller

Read Controller

WSTRB Handler

Response Handler
```

All outputs are registered to ensure protocol stability.

---

# 7. Error Handling Integration

Errors may originate from:

```text
Address Generation

Protocol Execution

Timeout Detection

AXI Slave Responses

WSTRB Validation
```

The Response Handler reports errors through:

```text
rsp_err_valid

rsp_err_code

rsp_err_addr

rsp_err_beat

rsp_err_id
```

Detailed definitions are documented in:

```text
DexterLab AXI-Lite Error Model.md
```

---

# 8. Command Completion Model

The backend follows the standardized DexterLab completion architecture.

Command completion occurs through:

```text
rsp_end_cmd
```

Generation sequence:

```text
Last Beat Complete
        |
        v
Response Published
        |
        v
rsp_end_cmd
```

A command is not considered complete until:

```text
rsp_end_cmd = '1'
```

has been generated.

---

# 9. Related Documentation

This document is part of the AXI-Lite backend documentation suite.

Related documents:

```text
DexterLab AXI-Lite Backend.md

DexterLab AXI-Lite Architecture Diagrams.md

DexterLab AXI-Lite Command Mapping.md

DexterLab AXI-Lite Timing Specification.md

DexterLab AXI-Lite Error Model.md

DexterLab AXI-Lite Integration Guide.md
```

Core DexterLab references:

```text
Architecture Overview

Command Interface

Command Flow

Design Principles
```

---

# 10. Summary

The AXI-Lite backend provides a complete execution engine for the DexterLab command architecture.

Although AXI-Lite supports only single-beat transactions, the backend preserves compatibility with the complete DexterLab command set through:

```text
Command Sequencing

Beat Tracking

Address Generation

Response Aggregation

Command Completion
```

while maintaining full AXI-Lite protocol compliance and deterministic behavior.

Version 1.2.0 maintains full backward compatibility while aligning documentation and validation activities with the current DexterLab Parser v1.3.0 ecosystem.

---

# End of Document
