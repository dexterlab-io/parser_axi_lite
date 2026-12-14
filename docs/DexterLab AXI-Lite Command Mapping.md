# DexterLab AXI-Lite Command Mapping

Version: 1.2.0

This document describes how protocol-independent DexterLab commands are translated into AXI-Lite transactions by the AXI-Lite backend.

The backend receives commands through:

```text
t_cmd_out
```

and converts them into AXI-Lite transactions using the standard channels:

```text
AW
W
B

AR
R
```

The mapping preserves the command semantics defined by the DexterLab architecture while remaining fully compliant with AXI-Lite protocol limitations.

Version 1.2.0 maintains the established command translation model while aligning the AXI-Lite backend with the current DexterLab Parser ecosystem.

---

# 1. Architecture Context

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

The backend is responsible for protocol execution.

Command semantics remain defined by the DexterLab command architecture.

---

# 2. Supported Command Classes

The AXI-Lite backend supports:

## Single Operations

```text
READ

WRITE

CHECK

WSTRB_WRITE
```

---

## Burst Operations

```text
BURST_READ

BURST_WRITE

BURST_CHECK
```

---

## FIFO Operations

```text
FIFO_READ

FIFO_WRITE

FIFO_CHECK
```

---

## WRAP Operations

```text
WRAP_READ

WRAP_WRITE

WRAP_CHECK
```

---

# 3. AXI-Lite Sequencing Model

AXI-Lite does not support native burst transactions.

To preserve compatibility with the complete DexterLab command set, the backend internally expands multibeat commands into deterministic sequences of AXI-Lite single-beat transactions.

Example:

```text
BURST_WRITE

Address = 0x1000

Length  = 4
```

Execution sequence:

```text
WRITE Beat 0 → Address 0x1000

WRITE Beat 1 → Address 0x1004

WRITE Beat 2 → Address 0x1008

WRITE Beat 3 → Address 0x100C
```

At the parser interface:

```text
One BURST_WRITE Command
```

At the AXI-Lite interface:

```text
Four Independent AXI-Lite Writes
```

The parser remains unaware of the underlying protocol implementation.

---

# 4. Write Command Mapping

The AXI-Lite backend executes write commands through:

```text
AW Channel

W Channel

B Channel
```

---

# 5. Single Write Mapping

Logical command:

```text
WRITE
```

AXI-Lite mapping:

```text
AWVALID = 1

WVALID  = 1

WSTRB   = cmd_wstrb
```

Response path:

```text
BRESP
    |
    v
t_rsp_in
```

Characteristics:

- One address phase
- One data phase
- One write response

---

# 6. BURST Write Mapping

Logical command:

```text
BURST_WRITE
```

Execution model:

```text
BURST_WRITE
        |
        v
+----------------+
| Command        |
| Sequencer      |
+----------------+
        |
        v

WRITE Beat 0

WRITE Beat 1

WRITE Beat 2

...
```

Address generation:

```text
addr_0 = base_addr

addr_1 = base_addr + size

addr_2 = base_addr + 2*size

...
```

Each generated beat becomes an independent AXI-Lite write transaction.

---

# 7. FIFO Write Mapping

Logical command:

```text
FIFO_WRITE
```

Execution model:

```text
FIFO_WRITE
        |
        v

Multiple AXI-Lite Writes
```

Address generation:

```text
addr_n = base_addr
```

for every generated beat.

Example:

```text
Beat 0 → 0x3000

Beat 1 → 0x3000

Beat 2 → 0x3000
```

The AXI-Lite bus still sees independent transactions.

---

# 8. WRAP Write Mapping

Logical command:

```text
WRAP_WRITE
```

Execution model:

```text
WRAP_WRITE
        |
        v

Address Generator
        |
        v

Multiple AXI-Lite Writes
```

Example:

```text
Wrap Boundary
       |
       v

addr_0

addr_1

addr_2

Wrap

addr_0
```

The backend preserves WRAP semantics while generating valid AXI-Lite accesses.

---

# 9. Read Command Mapping

Read commands are executed through:

```text
AR Channel

R Channel
```

---

# 10. Single Read Mapping

Logical command:

```text
READ
```

AXI-Lite mapping:

```text
ARVALID = 1
```

Expected response:

```text
RVALID

RDATA

RRESP
```

Characteristics:

- One address phase
- One read phase
- One response

---

# 11. BURST Read Mapping

Logical command:

```text
BURST_READ
```

Execution sequence:

```text
READ Beat 0

READ Beat 1

READ Beat 2

...
```

Address generation:

```text
addr_0

addr_1

addr_2

...
```

using standard incrementing semantics.

---

# 12. FIFO Read Mapping

Logical command:

```text
FIFO_READ
```

Address generation:

```text
addr_n = base_addr
```

for every generated transaction.

Used for FIFO-style peripherals.

---

# 13. WRAP Read Mapping

Logical command:

```text
WRAP_READ
```

Address generation follows DexterLab WRAP semantics.

The backend generates the required wrapped sequence while remaining fully AXI-Lite compliant.

---

# 14. Byte Enable Mapping

The write mask:

```text
cmd_wstrb
```

maps directly to:

```text
WSTRB
```

Rules:

```text
WSTRB[i] = 1
    -> byte written

WSTRB[i] = 0
    -> byte preserved
```

No transformation is applied.

---

# 15. ID Mapping

Command correlation uses:

```text
cmd_id
```

The backend preserves the command identifier throughout execution.

Responses contain:

```text
rsp_id
```

allowing command-response correlation.

---

# 16. Response Mapping

AXI-Lite responses are translated into DexterLab responses.

---

## Write Responses

```text
BRESP
```

maps to:

```text
t_rsp_in
```

---

## Read Responses

```text
RRESP
```

maps to:

```text
t_rsp_in
```

---

# 17. AXI Response Translation

| AXI Response | DexterLab Result |
|--------------|------------------|
| OKAY | Success |
| SLVERR | Error |
| DECERR | Error |

Additional backend error information may be generated when required.

---

# 18. Backend Generated Errors

Possible error categories include:

```text
Alignment Errors

Boundary Errors

Sequencing Errors

WSTRB Errors

Timeout Errors
```

Errors are reported through:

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

# 19. Command Completion Mapping

The backend follows the standard DexterLab completion model.

Command completion occurs through:

```text
rsp_end_cmd
```

Example:

```text
Last Generated Beat
        |
        v
Last Response Accepted
        |
        v
rsp_end_cmd
```

Command execution is not considered complete until:

```text
rsp_end_cmd = '1'
```

---

# 20. Locked Command Sequences

Protected command sequences use:

```text
cmd_lock
```

Important:

```text
cmd_lock is interpreted by the Arbiter.
```

The AXI-Lite backend itself does not implement ownership management.

The backend executes commands normally while ownership is maintained externally.

---

# 21. Related Documentation

This document is part of the AXI-Lite backend documentation suite.

```text
DexterLab AXI-Lite Backend.md

DexterLab AXI-Lite Architecture.md

DexterLab AXI-Lite Architecture Diagrams.md

DexterLab AXI-Lite Timing Specification.md

DexterLab AXI-Lite Error Model.md

DexterLab AXI-Lite Integration Guide.md
```

---

# 22. Summary

The AXI-Lite backend provides a deterministic and protocol-compliant mapping from DexterLab commands to AXI-Lite transactions.

Although AXI-Lite supports only single-beat bus accesses, the backend maintains compatibility with the complete DexterLab command architecture through:

```text
Command Sequencing

Address Generation

Response Aggregation

Command Completion
```

allowing identical command streams to execute correctly on both AXI-Lite and AXI-FULL backends.

Version 1.2.0 maintains full backward compatibility and introduces no behavioral changes to the AXI-Lite command translation model.

---

# End of Document
