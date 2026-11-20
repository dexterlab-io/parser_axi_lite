# GHDL Simulation Environment

AXI-Lite Backend

Version: 1.1.0

Directory:

```text
parser_axi_lite/sim/ghdl/core
```

---

# Overview

This directory contains the GHDL simulation environment for the DexterLab AXI-Lite backend.

The simulation environment validates:

```text
AXI-Lite Backend RTL

DexterLab Command Architecture Integration

AXI-Lite Write Transactions

AXI-Lite Read Transactions

VALID / READY Handshake Behavior

WSTRB Propagation

Response Generation

Error Reporting

Command Completion
```

The simulation includes the complete AXI-Lite testbench environment and supports both standalone backend verification and full command-flow validation.

For architectural and protocol details, refer to the documentation located in:

```text
parser_axi_lite/docs
```

---

# AXI-Lite Command Sequencing

AXI-Lite does not support native burst transactions.

To preserve compatibility with the complete DexterLab command set, the backend internally expands multibeat commands into deterministic sequences of AXI-Lite single-beat transactions.

Supported commands include:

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

Example:

```text
BURST_WRITE (Length = 4)

        ↓

WRITE Beat 0

WRITE Beat 1

WRITE Beat 2

WRITE Beat 3
```

Address generation remains consistent with DexterLab command semantics while AXI-Lite transactions remain strictly single-beat.

The simulation environment validates this sequencing behavior.

---

# Directory Structure

| File / Directory | Description |
|------------------|-------------|
| Makefile | Build, elaborate, simulate, and waveform automation |
| tb_axi_lite.vhd | Top-level AXI-Lite testbench |
| workdir/ | GHDL working directory |
| wave.ghw | Generated GHW waveform |
| wave.vcd | Generated VCD waveform |
| wave.fst | Generated FST waveform |
| README.md | This document |

---

# Source Import Structure

The Makefile automatically imports:

```text
Parser Sources

Backend Sources

Testbench Sources
```

from the project hierarchy.

Typical source groups include:

```text
Parser RTL

AXI-Lite Backend RTL

Packages

Testbench Components

Verification Models
```

No manual source management is normally required.

---

# Requirements

Required software:

```text
GHDL (LLVM Backend Recommended)

GTKWave

GNU Make
```

Supported environments:

```text
Linux

MSYS2 / MINGW64

WSL
```

Supported VHDL versions:

```text
VHDL-93

VHDL-2002

VHDL-2008
```

---

# Makefile Features

The Makefile supports:

```text
Separate RTL Compilation

Separate Testbench Compilation

Selectable VHDL Standard

Selectable Waveform Format

Batch Simulation

Interactive Simulation

Automatic Cleanup
```

Default top-level entity:

```text
tb_axi_lite
```

Default waveform format:

```text
ghw
```

---

# Running the Simulation

## Full Flow

Compile, elaborate, and simulate:

```bash
make all
```

This performs:

```text
Cleanup

RTL Compilation

Testbench Compilation

Elaboration

Simulation
```

---

## Batch Simulation

Run simulation only:

```bash
make sim
```

Typical command:

```bash
ghdl -r tb_axi_lite --wave=wave.ghw --stop-time=200us
```

The stop time may be adjusted in the Makefile.

---

## Interactive Simulation

Run simulation and automatically open GTKWave:

```bash
make simwave
```

This target:

```text
Removes Existing Waveform

Runs Simulation

Generates New Waveform

Opens GTKWave
```

Recommended for protocol debugging.

---

# Waveform Viewing

Open the generated waveform:

```bash
make wave
```

Equivalent command:

```bash
gtkwave wave.ghw &
```

---

# Recommended Signals to Monitor

## Command Interface

```text
cmd_valid

cmd_ready
```

---

## Response Interface

```text
rsp_valid

rsp_data

rsp_err_valid

rsp_err_code

rsp_end_cmd
```

---

## AXI Write Interface

```text
AWVALID
AWREADY

WVALID
WREADY

BVALID
BREADY
```

---

## AXI Read Interface

```text
ARVALID
ARREADY

RVALID
RREADY
```

---

# Debug Logging

Debug output is controlled through:

```vhdl
constant ENABLE_DEBUG_LOG : boolean := false;
```

located in:

```text
cmd_cfg.vhd
```

---

## Debug Disabled

Default configuration:

```vhdl
ENABLE_DEBUG_LOG := false;
```

Behavior:

```text
No Debug Messages

Warnings Remain Active

Errors Remain Active

Fatal Conditions Remain Active
```

---

## Debug Enabled

Enable logging:

```vhdl
ENABLE_DEBUG_LOG := true;
```

Behavior:

```text
Command Execution Logs

AXI Transaction Logs

Sequencing Logs

Error Reporting Logs

Command Completion Logs
```

Recommended during development and debugging.

---

# Validation Coverage

The simulation environment validates:

```text
Single Transfers

BURST Sequencing

FIFO Sequencing

WRAP Sequencing

WSTRB Propagation

VALID / READY Handshakes

Response Generation

Error Reporting

Timeout Handling

rsp_end_cmd Generation
```

---

# Cleaning

Remove generated build artifacts:

```bash
make clean
```

Typical cleanup includes:

```text
workdir/*.o

workdir/*.cf

wave.ghw

wave.vcd

wave.fst

Build Artifacts
```

---

# Documentation References

For complete information refer to:

```text
DexterLab AXI-Lite Backend

DexterLab AXI-Lite Architecture

DexterLab AXI-Lite Architecture Diagrams

DexterLab AXI-Lite Command Mapping

DexterLab AXI-Lite Timing Specification

DexterLab AXI-Lite Error Model

DexterLab AXI-Lite Integration Guide

DexterLab AXI-Lite Quickstart Guide
```

located in:

```text
parser_axi_lite/docs
```

---

# Summary

This directory provides the complete GHDL-based verification environment for the DexterLab AXI-Lite backend.

The environment validates:

```text
AXI-Lite Protocol Compliance

Command Sequencing

Response Generation

Error Handling

Command Completion

Parser Integration
```

and serves as the primary open-source simulation environment for backend development and verification.

---

# End of Document
