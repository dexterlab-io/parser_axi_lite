# DexterLab AXI-Lite Backend

Version: 1.1.0

Release Date: 2026-10-08

Compatible With:

```text
DexterLab Parser v1.1.0
```

Status:

```text
Stable
```

---

# Release Overview

This release introduces the AXI-Lite backend aligned with the DexterLab Parser v1.1.0 architecture.

The backend provides a complete AXI-Lite execution engine fully integrated with the standard DexterLab command ecosystem.

The implementation supports both native single-transfer commands and multibeat command execution through AXI-Lite transaction sequencing.

---

# Key Features

The AXI-Lite backend provides:

- Single-beat AXI-Lite write transactions
- Single-beat AXI-Lite read transactions
- AXI-Lite VALID/READY handshake handling
- Byte-enable propagation (WSTRB)
- Deterministic response generation
- Standardized DexterLab response handling
- Command completion through `rsp_end_cmd`
- Full integration with the DexterLab command architecture

---

# Multibeat Command Support

AXI-Lite does not support native burst transactions.

To preserve full compatibility with the DexterLab command set, the backend supports:

```text
BURST_READ
BURST_WRITE

FIFO_READ
FIFO_WRITE

WRAP_READ
WRAP_WRITE

BURST_CHECK
FIFO_CHECK
WRAP_CHECK
```

through internal command expansion.

Multibeat commands are executed as a sequence of AXI-Lite single-beat transactions.

Example:

```text
BURST_WRITE (Length = 4)

        ↓

WRITE Beat 0

WRITE Beat 1

WRITE Beat 2

WRITE Beat 3
```

Address generation remains consistent with the command semantics defined by the DexterLab architecture:

```text
BURST  -> Incrementing Addresses

FIFO   -> Constant Address

WRAP   -> Wrapped Address Sequence
```

while AXI-Lite traffic remains strictly single-beat.

---

# Supported AXI-Lite Features

Supported protocol features:

```text
AW Channel

W Channel

B Channel

AR Channel

R Channel

WSTRB Propagation

READY / VALID Flow Control
```

The backend intentionally follows AXI-Lite limitations and therefore does not generate:

```text
AWLEN

ARLEN

WLAST

RLAST

AXI Bursts
```

---

# Response Model

The backend implements the standardized DexterLab response model:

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

Command execution is not considered complete until:

```text
rsp_end_cmd
```

has been generated.

---

# Validation Status

The backend has been validated using:

```text
GHDL

Vivado / XSIM
```

Validation coverage includes:

```text
Single Transfers

Burst Emulation

FIFO Emulation

WRAP Emulation

WSTRB Handling

Response Generation

Error Reporting

Timeout Handling

Command Completion
```

---

# Documentation

The release includes:

```text
Architecture Documentation

Architecture Diagrams

Command Mapping

Timing Specification

Error Model

Integration Guide

Quickstart Guide

Simulation Guides
```

following the DexterLab Documentation Suite structure.

---

# Previous Version

Version:

```text
1.0.0
```

Status:

```text
Stable
```

---

# Changes Since Version 1.0.0

Major updates include:

```text
Alignment with DexterLab Parser v1.1.0

Updated Command Architecture

Unified Response Model

rsp_end_cmd Integration

Updated Documentation Suite

Multibeat Command Sequencing Documentation

Error Model Improvements
```

---

# Notes

The AXI-Lite backend serves as the AXI-Lite execution layer of the DexterLab ecosystem.

Although AXI-Lite does not support native burst transactions, the backend maintains compatibility with the complete DexterLab command model by automatically translating multibeat commands into deterministic sequences of single-beat AXI-Lite accesses.

This allows the same command streams to be executed on both AXI-FULL and AXI-Lite backends without modification.

---

# End of Document
