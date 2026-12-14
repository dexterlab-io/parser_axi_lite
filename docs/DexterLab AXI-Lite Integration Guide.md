# DexterLab AXI-Lite Integration Guide

Version: 1.2.0

This document provides guidelines for integrating the DexterLab AXI-Lite backend into AXI-Lite based systems.

It covers:

- Clocking
- Reset strategy
- AXI-Lite bus integration
- Memory integration
- Peripheral integration
- Arbiter interaction
- Command interface integration
- System-level recommendations

The AXI-Lite backend is designed to integrate cleanly into FPGA designs, SoC architectures, and verification environments while preserving the standard DexterLab command model.

Version 1.2.0 maintains the established integration model while aligning the backend documentation and validation flow with the current DexterLab Parser ecosystem.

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

Command semantics remain defined by the DexterLab architecture.

---

# 1.1 Supported Command Sources

The AXI-Lite backend is designed to operate with multiple command sources.

Typical command sources include:

```text
DexterLab Parser

Custom VHDL Masters

Interrupt Handlers

Event-Driven State Machines

Application-Specific Controllers
```

The standard DexterLab software flow uses the Parser as the primary command source.

In this configuration the Parser performs extensive semantic validation before commands reach the backend.

Typical parser-side validation includes:

```text
Command Consistency Checks

Burst Length Validation

WRAP Validation

FIFO Validation

4KB Boundary Checks

Burst Splitting (>256 Beats)
```

However, the AXI-Lite backend does not assume that commands always originate from the Parser.

For this reason the backend performs defensive validation and command consistency checks internally.

This allows safe operation even when commands are generated directly by hardware logic without passing through the Parser layer.

Examples include:

```text
Custom Masters

Application-Specific State Machines

Interrupt-Driven Controllers

Verification Components
```

The command interface therefore remains identical regardless of the command source.

---

# 2. Clock and Reset

## 2.1 Clock Domain

The AXI-Lite backend is designed for a single synchronous clock domain.

Requirements:

```text
Single System Clock

Synchronous Operation

No Internal Clock Domain Crossings
```

Recommended configuration:

```text
Parser

Arbiter

AXI-Lite Backend

AXI-Lite Slave
```

all operating on the same clock.

---

## 2.2 Reset Strategy

Recommended reset scheme:

```text
Active-High

Synchronous Reset
```

Requirements:

- Reset clears all backend FSMs
- Reset clears transaction state
- Reset clears response state
- Reset returns the backend to IDLE

---

# 3. AXI-Lite Bus Integration

The backend exposes the standard AXI-Lite interface.

---

## Write Address Channel

```text
AWVALID

AWREADY

AWADDR

AWPROT
```

---

## Write Data Channel

```text
WVALID

WREADY

WDATA

WSTRB
```

---

## Write Response Channel

```text
BVALID

BREADY

BRESP
```

---

## Read Address Channel

```text
ARVALID

ARREADY

ARADDR

ARPROT
```

---

## Read Data Channel

```text
RVALID

RREADY

RDATA

RRESP
```

---

# 4. AXI-Lite Slave Requirements

The connected AXI-Lite slave should support:

```text
Single-Beat Reads

Single-Beat Writes

WSTRB Handling

Synchronous Operation
```

Recommended:

```text
Registered Outputs

Deterministic Decode Logic

Partial Write Support
```

---

# 5. AXI-Lite Command Sequencing

AXI-Lite does not support native burst transactions.

To preserve compatibility with the complete DexterLab command set, the backend internally sequences multibeat commands.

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
BURST_WRITE

Length = 4
```

Execution:

```text
WRITE Beat 0

WRITE Beat 1

WRITE Beat 2

WRITE Beat 3
```

Each generated beat is executed as a valid AXI-Lite transaction.

The parser remains unaware of the selected backend type.

Similarly, custom hardware masters may generate commands directly without requiring Parser involvement.

The backend therefore performs all sequencing locally and does not depend on parser-side burst expansion.

---

# 6. RAM Integration

## 6.1 General Recommendations

RAM subsystems should:

- Support synchronous operation
- Support byte enables
- Support deterministic latency
- Respect address-alignment requirements

Example:

```text
Registered Output RAM

WSTRB-Aware Write Logic
```

---

## 6.2 Partial Writes

The backend directly propagates:

```text
cmd_wstrb
        |
        v
      WSTRB
```

RAM implementations should support:

```text
Byte Writes

Halfword Writes

Word Writes
```

without modifying unaffected bytes.

---

# 7. Peripheral Integration

Typical peripherals include:

```text
UART

SPI

GPIO

DMA Control

Status Registers
```

Peripheral requirements:

- Deterministic addressing
- Stable register map
- WSTRB support where applicable
- Documented access behavior

---

## FIFO-Oriented Peripherals

The backend supports:

```text
FIFO_READ

FIFO_WRITE
```

through internal sequencing.

The generated AXI-Lite accesses maintain a constant address while preserving FIFO semantics.

---

## WRAP-Oriented Memory Regions

The backend supports:

```text
WRAP_READ

WRAP_WRITE
```

through internal address generation.

The connected slave remains a standard AXI-Lite target and does not require native WRAP support.

The backend preserves WRAP semantics by generating the appropriate sequence of AXI-Lite addresses internally.

---

# 8. Arbiter Integration

The AXI-Lite backend is ownership-agnostic.

Arbitration is performed externally by the DexterLab Arbiter.

Responsibilities of the Arbiter include:

```text
Scheduling

Ownership Management

Command Routing

Response Routing

Locked Sequence Enforcement
```

---

## Locked Command Sequences

The backend supports:

```text
cmd_lock
```

Important:

```text
cmd_lock does not change AXI-Lite behavior.
```

The signal is interpreted by the Arbiter.

The backend continues normal transaction execution.

---

# 9. Parser Integration

The backend connects through the standardized DexterLab interfaces.

## Command Interface

```text
t_cmd_out
```

Provides:

```text
Address

Data

WSTRB

Length

ID

Attributes
```

---

## Response Control Interface

```text
t_rsp_out
```

Provides:

```text
rsp_ready

rsp_err_ready
```

---

## Response Interface

```text
t_rsp_in
```

Provides:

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

# 10. Address Map Strategy

The backend imposes no address-map restrictions.

Address assignment remains the responsibility of the integrator.

Recommended organization:

```text
RAM Regions

Peripheral Regions

FIFO Regions

Reserved Regions
```

Additional guidance is documented in:

```text
DexterLab AXI-Lite Address Map Guidelines.md
```

---

# 11. Verification Recommendations

Recommended validation flow:

```text
Single READ

Single WRITE

BURST_READ

BURST_WRITE

FIFO_READ

FIFO_WRITE

WRAP_READ

WRAP_WRITE
```

Then verify:

```text
WSTRB Handling

Error Reporting

Timeout Conditions

rsp_end_cmd Generation
```

Additionally verify:

```text
Custom Command Sources

Command Source Independence

Defensive Validation

Boundary Checking

Locked Sequences
```

when the backend is used without the standard Parser flow.

---

# 12. Integration Checklist

Before release verify:

```text
[ ] Single Clock Domain Verified

[ ] Reset Behavior Verified

[ ] AXI-Lite Slave Verified

[ ] WSTRB Handling Verified

[ ] BURST Sequencing Verified

[ ] FIFO Sequencing Verified

[ ] WRAP Sequencing Verified

[ ] Response Routing Verified

[ ] cmd_lock Behavior Verified

[ ] rsp_end_cmd Verified

[ ] Address Map Reviewed

[ ] Custom Command Source Verified

[ ] Regression Suite Passed
```

---

# 13. Related Documentation

Backend documentation:

```text
DexterLab AXI-Lite Backend.md

DexterLab AXI-Lite Architecture.md

DexterLab AXI-Lite Architecture Diagrams.md

DexterLab AXI-Lite Command Mapping.md

DexterLab AXI-Lite Timing Specification.md

DexterLab AXI-Lite Error Model.md
```

Additional references:

```text
DexterLab AXI-Lite Address Map Guidelines.md

DexterLab AXI-Lite Quickstart Guide.md

DexterLab AXI-Lite Testbench Architecture.md
```

Core DexterLab references:

```text
Architecture Overview

Command Interface

Command Flow

Design Principles
```

---

# 14. Summary

The AXI-Lite backend integrates cleanly into AXI-Lite SoC environments while maintaining compatibility with the complete DexterLab command architecture.

The backend supports command generation from both:

```text
DexterLab Parser

Custom Hardware Masters
```

and therefore performs defensive validation independently from the parser layer.

Although AXI-Lite supports only single-beat protocol transactions, the backend preserves support for:

```text
BURST Operations

FIFO Operations

WRAP Operations

WSTRB Operations

Command Completion
```

through deterministic internal command sequencing while remaining fully AXI-Lite compliant.

Version 1.2.0 introduces no integration-model changes and remains fully backward compatible with previous AXI-Lite backend releases.

---

# End of Document
