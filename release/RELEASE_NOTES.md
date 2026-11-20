# DexterLab AXI-Lite Backend — Release Notes

Version: 1.1.0

Release Date: 2026-10-08

Status:

```text
Stable
```

Compatible With:

```text
DexterLab Parser v1.1.0
```

---

# Overview

Release 1.1.0 introduces the AXI-Lite backend aligned with the DexterLab Parser v1.1.0 command architecture.

The backend provides a complete AXI-Lite execution engine capable of executing protocol-independent DexterLab commands while preserving the standardized command and response model.

Although AXI-Lite does not support native burst transactions, the backend maintains compatibility with the complete DexterLab command set through internal transaction sequencing.

This release includes:

- AXI-Lite RTL implementation
- Updated command architecture support
- Updated response model
- Complete documentation suite
- GHDL simulation environment
- Vivado / XSIM simulation environment

---

# Key Features

## AXI-Lite RTL Backend

Supported protocol features:

```text
Single-Beat Write Transactions (AW, W, B)

Single-Beat Read Transactions (AR, R)

VALID / READY Handshake Handling

WSTRB Propagation

Deterministic Response Handling

Fully Synchronous Design
```

---

## Multibeat Command Support

AXI-Lite does not provide native burst support.

The backend therefore implements transaction sequencing for:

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

by converting multibeat commands into multiple AXI-Lite single-beat accesses.

Example:

```text
BURST_WRITE (Length = 4)

        ↓

WRITE Beat 0

WRITE Beat 1

WRITE Beat 2

WRITE Beat 3
```

This allows command streams to remain compatible across AXI-Lite and AXI-FULL backends.

---

# Parser Integration

The backend integrates with the standard DexterLab interfaces:

```text
t_cmd_out

t_rsp_out

t_rsp_in
```

The implementation supports:

```text
cmd_lock

rsp_end_cmd
```

through the standard DexterLab command architecture.

No wrapper is required.

---

# Response Model

The backend implements the standardized DexterLab response architecture:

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

This aligns AXI-Lite behavior with the current DexterLab ecosystem.

---

# Testbench and Simulation

## Testbench

The release includes:

```text
AXI-Lite Slave Model

RAM Model

Command Generator

Monitors

Scoreboard
```

providing full protocol verification.

---

## GHDL Simulation

Features:

```text
Makefile Automation

Waveform Generation

Debug Logging

Regression Execution
```

---

## Vivado / XSIM Simulation

Features:

```text
xvhdl / xelab / xsim Flow

Batch Simulation

GUI Debugging

Waveform Database Support

Cleanup Automation
```

---

# Documentation

Included documentation:

```text
DexterLab AXI-Lite Backend

DexterLab AXI-Lite Architecture

DexterLab AXI-Lite Architecture Diagrams

DexterLab AXI-Lite Command Mapping

DexterLab AXI-Lite Timing Specification

DexterLab AXI-Lite Error Model

DexterLab AXI-Lite Integration Guide

DexterLab AXI-Lite Quickstart Guide

DexterLab AXI-Lite Testbench Architecture

DexterLab AXI-Lite Address Map Guidelines

Simulation Guides
```

All documentation follows the DexterLab Documentation Suite structure.

---

# Stability and Validation

The AXI-Lite backend has been validated through:

```text
GHDL Simulation

Vivado / XSIM Simulation
```

Verification coverage includes:

```text
Single Transfers

Burst Emulation

FIFO Emulation

WRAP Emulation

WSTRB Operations

Response Generation

Error Reporting

Timeout Handling

Command Completion
```

The backend is considered stable and ready for integration into FPGA, SoC, educational, and research environments.

---

# Known Limitations

AXI-Lite protocol limitations remain applicable:

```text
No Native AXI Bursts

No AWLEN

No ARLEN

No WLAST

No RLAST
```

The backend compensates for these limitations through command sequencing.

Current implementation assumptions:

```text
Single AXI-Lite Master

Single Clock Domain
```

Optional AXI features not used:

```text
QoS

Region

User Signals
```

---

# Future Work

Planned enhancements include:

```text
AHB-Lite Backend

TileLink-UL Backend

Additional Verification Coverage

Extended Diagnostics

Additional Integration Examples
```

---

# Summary

Release 1.1.0 delivers a complete, stable, and fully documented AXI-Lite backend aligned with the DexterLab Parser v1.1.0 architecture.

The backend preserves compatibility with the complete DexterLab command model by translating multibeat commands into deterministic sequences of AXI-Lite single-beat accesses, allowing the same command streams to execute consistently across AXI-Lite and AXI-FULL implementations.

---

# End of Document
