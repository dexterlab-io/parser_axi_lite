# DexterLab AXI-Lite Backend Documentation

Version: 1.2.0

Directory:

```text
parser_axi_lite/docs
```

This directory contains the complete documentation suite for the DexterLab AXI-Lite backend.

The AXI-Lite backend implements the AXI-Lite execution layer of the DexterLab command architecture.

Although AXI-Lite is a single-beat protocol, the backend preserves compatibility with the complete DexterLab command set by internally sequencing multibeat commands into deterministic AXI-Lite single-beat accesses.

The documentation is organized into modular documents that may be read independently or as part of the complete AXI-Lite documentation suite.

Version 1.2.0 maintains full compatibility with the current DexterLab parser ecosystem while preserving the established AXI-Lite execution model.

---

# AXI-Lite Architecture Position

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

Command semantics are defined by the DexterLab architecture.

Protocol execution is implemented entirely by the AXI-Lite backend.

---

# 1. Core Backend Documentation

## DexterLab AXI-Lite Backend

```text
DexterLab AXI-Lite Backend.md
```

High-level overview of the backend.

Topics include:

```text
Backend Responsibilities

Supported Features

Command Sequencing

Response Architecture

Simulation Support

Integration Overview
```

---

## DexterLab AXI-Lite Architecture

```text
DexterLab AXI-Lite Architecture.md
```

Detailed description of the backend architecture.

Topics include:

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

---

## DexterLab AXI-Lite Architecture Diagrams

```text
DexterLab AXI-Lite Architecture Diagrams.md
```

ASCII diagrams illustrating:

```text
Backend Hierarchy

Command Sequencing

Address Generation

Read Path

Write Path

Response Pipeline

Command Completion Flow
```

---

## DexterLab AXI-Lite Command Mapping

```text
DexterLab AXI-Lite Command Mapping.md
```

Defines how DexterLab commands are translated into AXI-Lite transactions.

Topics include:

```text
READ / WRITE

BURST Operations

FIFO Operations

WRAP Operations

WSTRB Mapping

Response Mapping

Command Completion
```

---

## DexterLab AXI-Lite Timing Specification

```text
DexterLab AXI-Lite Timing Specification.md
```

Formal definition of AXI-Lite timing behavior.

Topics include:

```text
AW Channel Timing

W Channel Timing

B Channel Timing

AR Channel Timing

R Channel Timing

Command Sequencing Timing

Backpressure Handling

Command Completion Timing
```

---

## DexterLab AXI-Lite Error Model

```text
DexterLab AXI-Lite Error Model.md
```

Defines backend-specific error handling.

Topics include:

```text
Alignment Errors

Boundary Errors

Sequencing Errors

WSTRB Errors

Timeout Conditions

AXI Slave Errors

Response Formatting
```

---

## DexterLab AXI-Lite Integration Guide

```text
DexterLab AXI-Lite Integration Guide.md
```

Guidelines for integrating the backend into complete systems.

Topics include:

```text
Clocking

Reset

AXI-Lite Slave Integration

RAM Integration

Peripheral Integration

Address Maps

Verification Recommendations
```

---

# 2. Supporting Documentation

## DexterLab AXI-Lite Address Map Guidelines

```text
DexterLab AXI-Lite Address Map Guidelines.md
```

Recommended address-map organization for:

```text
RAM Regions

Peripheral Regions

FIFO Regions

Sequenced Multibeat Operations
```

---

## DexterLab AXI-Lite Quickstart Guide

```text
DexterLab AXI-Lite Quickstart Guide.md
```

Rapid introduction covering:

```text
Basic Integration

Simulation Setup

Debugging

Verification Flow
```

---

## DexterLab AXI-Lite Testbench Architecture

```text
DexterLab AXI-Lite Testbench Architecture.md
```

Description of the verification environment.

Topics include:

```text
Command Generator

AXI-Lite Slave Model

RAM Model

FIFO Model

Monitors

Scoreboard

rsp_end_cmd Verification
```

---

# 3. Simulation Documentation

## GHDL Simulation

```text
sim_ghdl.md
```

Open-source simulation environment.

Topics include:

```text
Compilation

Simulation

Waveform Generation

Regression Testing

Debug Logging
```

---

## Vivado / XSIM Simulation

```text
sim_vivado.md
```

Vivado-based simulation environment.

Topics include:

```text
xvhdl

xelab

xsim

GUI Debugging

Waveform Inspection
```

---

# 4. DexterLab Command Compatibility

Although AXI-Lite supports only single-beat protocol transactions, the backend supports the complete DexterLab command set:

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

The backend maintains compatibility through internal command sequencing.

The parser remains completely independent of the selected backend implementation.

---

# 5. Dependency on DexterLab Core Documentation

The AXI-Lite backend inherits its command semantics from the DexterLab architecture.

Recommended core references:

```text
Architecture Overview

Design Principles

Command Interface

Command Flow

Command Set

Error Model

Verification Methodology
```

The AXI-Lite repository documents only AXI-Lite-specific behavior.

---

# 6. Documentation Philosophy

The AXI-Lite documentation follows the same principles used throughout the DexterLab ecosystem.

### Modular

Each document covers a specific subsystem or technical topic.

### Backend-Specific

Documentation focuses on AXI-Lite behavior without duplicating parser documentation.

### Protocol Accurate

Descriptions reflect actual backend implementation behavior and AXI-Lite protocol requirements.

### Simulation Neutral

Documentation supports:

```text
GHDL

Vivado / XSIM

Professional Simulators
```

### Cross-Linked

Documents reference related material for easier navigation.

### Consistent

Terminology follows:

```text
DexterLab Parser v1.3.0

AXI-Lite Backend v1.2.0
```

---

# 7. Recommended Reading Order

Recommended document order:

```text
DexterLab AXI-Lite Backend

DexterLab AXI-Lite Architecture

DexterLab AXI-Lite Architecture Diagrams

DexterLab AXI-Lite Command Mapping

DexterLab AXI-Lite Timing Specification

DexterLab AXI-Lite Error Model

DexterLab AXI-Lite Integration Guide
```

Supporting documents can then be consulted as needed.

---

# 8. Summary

The AXI-Lite documentation suite provides complete coverage of:

```text
Backend Architecture

Command Translation

Command Sequencing

Timing Behavior

Error Handling

Simulation

System Integration
```

The documentation is aligned with:

```text
DexterLab Parser v1.3.0

AXI-Lite Backend v1.2.0
```

and serves as the primary reference for developing, integrating, simulating, validating, and maintaining the AXI-Lite backend.

---

# End of Document
