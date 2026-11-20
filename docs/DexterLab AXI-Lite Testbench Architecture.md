# DexterLab AXI-Lite Testbench Architecture

Version: 1.1.0

This document describes the verification environment used for validating the DexterLab AXI-Lite backend.

The testbench is used by both:

```text
GHDL

Vivado / XSIM
```

simulation environments.

The verification environment validates both AXI-Lite protocol compliance and DexterLab command semantics.

---

# 1. Testbench Overview

The AXI-Lite testbench verifies:

```text
Single Transfers

BURST Sequencing

FIFO Sequencing

WRAP Sequencing

WSTRB Propagation

Response Generation

Error Reporting

Command Completion
```

The testbench is designed to validate the complete command architecture rather than only the AXI-Lite protocol layer.

---

# 2. Verification Architecture

```text
+-------------------------------------------------------+
|                     Testbench                         |
+-------------------------------------------------------+
|                                                       |
|  Command Generator                                    |
|           |                                           |
|           v                                           |
|  +---------------------------+                        |
|  | AXI-Lite Backend          |                        |
|  +---------------------------+                        |
|           |                                           |
|           v                                           |
|  +---------------------------+                        |
|  | AXI-Lite Slave Model      |                        |
|  +---------------------------+                        |
|                                                       |
|  Monitors                                             |
|  Scoreboard                                           |
|  Logging                                              |
|                                                       |
+-------------------------------------------------------+
```

---

# 3. Testbench Components

## 3.1 Device Under Test (DUT)

The DUT is the AXI-Lite backend.

Responsibilities under verification:

```text
Command Decode

Command Sequencing

Beat Tracking

Address Generation

Read Controller

Write Controller

WSTRB Handling

Response Generation

rsp_end_cmd Generation
```

---

## 3.2 AXI-Lite Slave Model

The AXI-Lite slave model provides a protocol-compliant target for backend verification.

Implemented functionality:

```text
AW Channel

W Channel

B Channel

AR Channel

R Channel
```

Supported behaviors:

```text
Read Transactions

Write Transactions

Backpressure

Error Injection

Response Generation
```

Supported error injection:

```text
SLVERR

DECERR
```

---

## 3.3 RAM Model

The RAM model is used to validate memory access behavior.

Supported verification:

```text
Single Writes

Single Reads

BURST Sequencing

WRAP Sequencing

WSTRB Operations
```

Capabilities:

```text
Data Storage

Data Verification

Partial Write Validation
```

---

## 3.4 FIFO Model

FIFO-style peripherals are used to validate:

```text
FIFO_READ

FIFO_WRITE
```

behavior.

Verification includes:

```text
Constant Address Access

Multiple Sequential Transactions

FIFO Semantics Preservation
```

---

## 3.5 Command Generator

The Command Generator produces DexterLab commands for backend execution.

Generated commands include:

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
```

Additional tests include:

```text
Alignment Tests

WSTRB Tests

Timeout Tests

Error Injection Tests
```

---

# 4. Command Sequencing Verification

One of the primary goals of the testbench is verifying command sequencing.

Example:

```text
BURST_WRITE

Length = 4
```

Expected behavior:

```text
Beat 0

Beat 1

Beat 2

Beat 3
```

Verification includes:

```text
Address Progression

Beat Ordering

Completion Detection

Response Collection
```

---

# 5. Write Monitor

The Write Monitor observes:

```text
AWVALID

AWREADY

WVALID

WREADY

WSTRB

BVALID

BREADY
```

Verification checks:

```text
Handshake Compliance

Address Correctness

Write Data Correctness

WSTRB Correctness

BRESP Handling
```

---

# 6. Read Monitor

The Read Monitor observes:

```text
ARVALID

ARREADY

RVALID

RREADY

RDATA

RRESP
```

Verification checks:

```text
Read Ordering

Address Correctness

Returned Data

Response Correctness
```

---

# 7. Response Monitor

The Response Monitor verifies DexterLab response behavior.

Observed signals:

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

Verification includes:

```text
Response Ordering

Error Reporting

Command Completion

ID Correlation
```

---

# 8. Scoreboard

The Scoreboard compares expected and observed behavior.

Tracked information:

```text
Expected Read Data

Expected Write Results

Expected Addresses

Expected Responses

Expected Errors

Expected Completion Events
```

Validation performed:

```text
Expected vs Actual Data

Expected vs Actual Responses

Expected vs Actual Error Reporting

Expected vs Actual rsp_end_cmd
```

---

# 9. Logging

Logging is controlled through:

```text
cmd_cfg.vhd
```

Configuration:

```vhdl
constant ENABLE_DEBUG_LOG : boolean := true;
```

Generated logs may include:

```text
Command Execution

Command Sequencing

Beat Completion

Address Generation

Read Operations

Write Operations

Response Publication

Error Detection

rsp_end_cmd Generation
```

---

# 10. Error Injection

The testbench supports controlled failure scenarios.

Examples:

```text
SLVERR Responses

DECERR Responses

Timeout Conditions

Illegal Addresses

WSTRB Violations
```

Verification confirms proper error propagation through:

```text
rsp_err_valid

rsp_err_code

rsp_err_addr

rsp_err_beat

rsp_err_id
```

---

# 11. Command Completion Verification

Special attention is given to command completion behavior.

Expected sequence:

```text
Last Generated Beat
        |
        v
Last Response Accepted
        |
        v
rsp_end_cmd
```

A command is considered complete only when:

```text
rsp_end_cmd
```

is generated.

---

# 12. Simulation Environments

The same verification architecture is used by:

```text
GHDL

Vivado / XSIM
```

This guarantees equivalent validation across both simulation environments.

---

# 13. Related Documentation

```text
DexterLab AXI-Lite Backend.md

DexterLab AXI-Lite Architecture.md

DexterLab AXI-Lite Architecture Diagrams.md

DexterLab AXI-Lite Command Mapping.md

DexterLab AXI-Lite Timing Specification.md

DexterLab AXI-Lite Error Model.md

DexterLab AXI-Lite Integration Guide.md
```

---

# 14. Summary

The AXI-Lite testbench provides a complete verification environment for validating:

```text
Protocol Compliance

Command Sequencing

Address Generation

WSTRB Handling

Response Reporting

Error Propagation

Command Completion
```

while ensuring compatibility between the AXI-Lite backend and the complete DexterLab command architecture.

---

# End of Document
