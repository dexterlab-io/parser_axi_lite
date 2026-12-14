# DexterLab AXI-Lite Backend

Version: 1.2.0

This document provides a high-level overview of the DexterLab AXI-Lite backend.

The AXI-Lite backend translates protocol-independent DexterLab commands into AXI-Lite transactions while preserving the command semantics defined by the DexterLab architecture.

Although AXI-Lite is a single-beat protocol, the backend supports the complete DexterLab command set by internally sequencing multibeat commands into deterministic AXI-Lite single-beat accesses.

Version 1.2.0 maintains the established AXI-Lite execution model while aligning the backend with the current DexterLab Parser ecosystem.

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

# 1.1 Backend Independence

Although the DexterLab Parser is the primary command source in standard deployments, the AXI-Lite backend is designed to operate independently from the Parser.

The backend may receive commands from:

```text
DexterLab Parser

Custom VHDL Masters

Interrupt Handlers

Event-Driven State Machines

Application-Specific Controllers
```

The Parser performs semantic validation before forwarding commands to the backend.

Typical parser-side validation includes:

```text
Command Consistency Checks

Burst Length Validation

WRAP Validation

FIFO Validation

4KB Boundary Checks

Burst Splitting (>256 Beats)
```

However, the AXI-Lite backend does not rely on parser-side validation.

To support direct hardware command generation, the backend performs defensive validation and command consistency checks internally.

This allows the backend to maintain safe and deterministic behavior regardless of the command source.

As a result, command semantics remain identical whether commands originate from the Parser or from custom hardware logic.

---

# 2. Purpose

The AXI-Lite backend enables the DexterLab ecosystem to communicate with:

```text
AXI-Lite Peripherals

Memory-Mapped Registers

RAM Blocks

Control Interfaces

SoC Subsystems
```

The backend converts protocol-independent commands into AXI-Lite compliant transactions while maintaining deterministic execution behavior.

---

# 3. Supported Features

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

---

# 4. AXI-Lite Command Sequencing

AXI-Lite does not support native burst transactions.

To preserve compatibility with the complete DexterLab command set, the backend sequences multibeat commands internally.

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

The parser remains unaware of the backend type and continues to use the standard DexterLab command model.

Likewise, custom hardware masters may issue the same command set directly.

The backend therefore performs all multibeat sequencing internally and does not depend on parser-side burst expansion.

---

# 5. Supported AXI-Lite Features

## Write Path

Supported functionality:

```text
AWVALID / AWREADY

WVALID / WREADY

WSTRB Propagation

BVALID / BREADY

BRESP Processing
```

---

## Read Path

Supported functionality:

```text
ARVALID / ARREADY

RVALID / RREADY

Read Data Capture

RRESP Processing
```

---

## Protocol Compliance

The backend follows all AXI-Lite protocol requirements.

AXI-Lite therefore does not use:

```text
AWLEN

ARLEN

WLAST

RLAST
```

All transfers remain single-beat at the bus level.

---

# 6. Interfaces

The backend communicates through the standard DexterLab interfaces.

---

## Command Interface

Commands are accepted through:

```text
t_cmd_out
```

Examples:

```text
cmd_addr

cmd_data

cmd_wstrb

cmd_len

cmd_id

cmd_lock
```

---

## Response Control Interface

Flow control is provided through:

```text
t_rsp_out
```

including:

```text
rsp_ready

rsp_err_ready
```

---

## Response Interface

Responses are generated through:

```text
t_rsp_in
```

including:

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

# 7. Internal Architecture

The backend contains:

```text
Command Decode Unit

Command Sequencer

Beat Counter

Address Generator

Write Controller

Read Controller

WSTRB Handler

Response Handler
```

All logic is synchronous and handshake-driven.

For architectural details refer to:

```text
DexterLab AXI-Lite Architecture.md
```

---

# 8. Error Handling

The backend supports deterministic error reporting.

Possible error sources include:

```text
Alignment Violations

Sequencing Errors

Boundary Violations

Timeout Conditions

AXI Slave Errors

WSTRB Validation Errors

Protocol Violations
```

Errors are reported through:

```text
rsp_err_valid

rsp_err_code

rsp_err_addr

rsp_err_beat

rsp_err_id
```

The backend performs defensive validation internally and does not assume that commands originate from the DexterLab Parser.

Detailed definitions are documented in:

```text
DexterLab AXI-Lite Error Model.md
```

---

# 9. Command Completion

The AXI-Lite backend follows the standard DexterLab completion model.

A command is not considered complete until:

```text
rsp_end_cmd
```

has been generated.

This applies equally to:

```text
Single Commands

BURST Commands

FIFO Commands

WRAP Commands
```

The parser therefore observes standard DexterLab completion semantics regardless of the underlying bus protocol.

---

# 10. Simulation Support

Two simulation environments are provided.

---

## GHDL

Provides:

```text
Fast Simulation

Waveform Generation

Regression Testing

Debug Logging
```

---

## Vivado / XSIM

Provides:

```text
Protocol Verification

GUI Debugging

Waveform Analysis

Interactive Inspection
```

---

Both environments validate:

```text
Single Transfers

Multibeat Sequencing

FIFO Sequencing

WRAP Sequencing

WSTRB Handling

Response Generation

Error Handling

rsp_end_cmd Generation

Parser Ecosystem Compatibility

Long-Term Regression Stability
```

The verification environment validates both protocol compliance and command-level behavior.

---

# 11. Integration Overview

The backend integrates into:

```text
RAM Systems

Register-Based Peripherals

AXI-Lite Slaves

SoC Architectures
```

Requirements include:

```text
Single Clock Domain

AXI-Lite Compliance

WSTRB Support

Proper Arbitration

Response Routing
```

The backend supports operation with both:

```text
DexterLab Parser

Custom Hardware Command Sources
```

Detailed integration guidance is documented in:

```text
DexterLab AXI-Lite Integration Guide.md
```

---

# 12. Related Documentation

This document is part of the AXI-Lite backend documentation suite.

Backend documentation:

```text
DexterLab AXI-Lite Architecture.md

DexterLab AXI-Lite Architecture Diagrams.md

DexterLab AXI-Lite Command Mapping.md

DexterLab AXI-Lite Timing Specification.md

DexterLab AXI-Lite Error Model.md

DexterLab AXI-Lite Integration Guide.md
```

Additional references:

```text
DexterLab AXI-Lite Address Map Guidelines.md

DexterLab AXI-Lite Quickstart Guide.md

DexterLab AXI-Lite Testbench Architecture.md
```

Core DexterLab documentation:

```text
Architecture Overview

Command Interface

Command Flow

Design Principles
```

---

# 13. Summary

The AXI-Lite backend provides the AXI-Lite execution layer of the DexterLab ecosystem.

The backend supports command generation from both:

```text
DexterLab Parser

Custom Hardware Masters
```

and therefore performs protocol execution, sequencing, and defensive validation independently from the command source.

Although AXI-Lite supports only single-beat bus transactions, the backend maintains compatibility with the complete DexterLab command architecture through:

```text
Command Sequencing

Address Generation

Response Aggregation

Command Completion

Defensive Validation
```

allowing identical command streams to execute on both AXI-Lite and AXI-FULL backends without modification.

Version 1.2.0 retains full backward compatibility while aligning the backend with the current DexterLab Parser v1.3.0 ecosystem.

---

# End of Document
