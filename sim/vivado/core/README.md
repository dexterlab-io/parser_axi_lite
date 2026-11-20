# Vivado XSIM Simulation Guide

AXI-Lite Backend

Version: 1.1.0

Directory:

```text
parser_axi_lite/sim/vivado/core
```

---

# Overview

This document describes how to run and debug the DexterLab AXI-Lite backend using the Vivado XSIM simulation environment.

XSIM provides:

```text
RTL Simulation

Interactive Debugging

Waveform Analysis

Protocol Verification

Regression Support
```

The simulation environment validates:

```text
AXI-Lite Backend RTL

DexterLab Command Architecture Integration

AXI-Lite Read Transactions

AXI-Lite Write Transactions

VALID / READY Handshake Behavior

WSTRB Propagation

Response Generation

Error Reporting

Command Completion
```

The environment supports both batch execution and interactive GUI-based debugging.

For architecture and protocol information, refer to the AXI-Lite documentation suite under:

```text
parser_axi_lite/docs
```

---

# AXI-Lite Command Sequencing

AXI-Lite does not support native burst transactions.

To preserve compatibility with the complete DexterLab command model, the backend internally expands multibeat commands into deterministic sequences of AXI-Lite single-beat transactions.

Supported command classes include:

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

Address generation remains consistent with DexterLab command semantics while all AXI-Lite bus traffic remains strictly single-beat.

The XSIM environment validates this sequencing behavior.

---

# Directory Structure

Located under:

```text
parser_axi_lite/sim/vivado/core
```

Typical contents:

| File / Directory | Description |
|------------------|-------------|
| Makefile | Build and simulation automation |
| xsim_env.bat | Vivado environment setup |
| stop_200us.tcl | Simulation stop script |
| README.md | This document |
| xsim.dir/ | XSIM working directory |
| *.wdb | Waveform database |
| *.log | Log files |
| *.jou | Vivado journal files |

---

# Source Import Structure

The Makefile automatically imports:

```text
Parser Sources

AXI-Lite Backend Sources

Packages

Testbench Sources

Verification Models
```

from the project hierarchy.

No manual source list maintenance is normally required.

---

# Requirements

Supported operating systems:

```text
Windows 10

Windows 11
```

Required tools:

```text
Vivado 2025.1 or Later
```

Required Vivado utilities:

```text
xvhdl

xelab

xsim
```

The Vivado installation must provide:

```text
settings64.bat
```

for environment initialization.

---

# Environment Setup

Before running a simulation, initialize the Vivado environment:

```cmd
xsim_env.bat
```

This script loads the Vivado toolchain and configures:

```text
PATH

Vivado Variables

Compiler Environment
```

After initialization the following commands become available:

```text
xvhdl

xelab

xsim
```

---

# Running the Simulation

## Full Simulation Flow

Compile, elaborate, and run the simulation:

```bash
make xsim
```

This flow performs:

```text
Cleanup

RTL Compilation

Testbench Compilation

Elaboration

Simulation Execution
```

---

## Batch Simulation

Typical execution sequence:

```text
xvhdl
   ↓
xelab
   ↓
xsim
```

Waveforms and simulation logs are generated automatically.

---

## GUI Simulation

Launch XSIM with the waveform viewer:

```bash
make xsim_gui
```

or manually:

```bash
xsim tb_axi_lite_sim --gui
```

The GUI allows:

```text
Waveform Browsing

Signal Tracing

Protocol Debugging

Transaction Inspection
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

Debug output is controlled from:

```text
cmd_cfg.vhd
```

Configuration:

```vhdl
constant ENABLE_DEBUG_LOG : boolean := false;
```

---

## Debug Disabled

Default behavior:

```vhdl
ENABLE_DEBUG_LOG := false;
```

Output:

```text
Warnings

Errors

Fatal Conditions
```

only.

---

## Debug Enabled

Enable logging:

```vhdl
ENABLE_DEBUG_LOG := true;
```

Output may include:

```text
Command Execution

Address Generation

Command Sequencing

AXI Transactions

Response Handling

Error Detection

rsp_end_cmd Generation
```

Messages appear directly in the XSIM console.

---

# Generated Files

Vivado may generate:

```text
xsim.dir/

tb_axi_lite_sim.wdb

*.log

*.jou

*.pb

.Xil/
*``

These files are required only*for simulation and debugging.

The**do not belong*to the RTL source tree.

---

# Va*idation Coverage

The simulation e*vironment validates:

*``text
Single Transfers

BURST Seq**ncing

FIFO Sequencing

WRAP Seque*cing

WSTRB Propagation

VALID / R*ADY Hand*hakes

Response Generation

Error *eporting

Timeout Handling

rsp_en*_cmd Generation
```

Coverage incl*des both*protocol-level verification and co*mand-level verification.

---

# C*eaning

Remove generated artifacts*

```bash
make clean
```

Typical*cleanup includes:

```text
.Xil/

*sim.dir/

*.log

*.jou

*.*b

*.wdb
```

and*temporary build*products.

---

# Documentation Re*erences*
For detailed information refer to*

```text
DexterLab AXI-Lite Backe*d

DexterLab AXI-Lite Architecture*
DexterLab AXI-Lite Architecture Diagrams

DexterLab AXI-Lite Command Mapping

DexterLab AXI-Lite Timing Specification

DexterLab AXI-Lite Error Model

DexterLab AXI-Lite Integration Guide

DexterLab AXI-Lite Quickstart Guide
```

located under:

```text
parser_axi_lite/docs
```

---

# Summary

Vivado XSIM provides the primary waveform-level verification environment for the DexterLab AXI-Lite backend.

The environment validates:

```text
AXI-Lite Protocol Compliance

Command Sequencing

Response Generation

Error Handling

Command Completion

DexterLab Integration
```

while providing full GUI-based debug capabilities for development, integration, and regression testing.

---

# End of Document
