AXI‑Lite Integration Guide
DexterLab Documentation Suite — 2026 Edition

This document provides guidelines for integrating the AXI‑Lite backend into AXI‑Lite‑based SoC designs.
It covers clocking, reset, bus connection, RAM/peripheral integration, arbitration, and parser interface requirements.

1. Clock and Reset
1.1 Clock Domain
The AXI‑Lite backend operates in a single synchronous clock domain.

Requirements:

one system clock (clk)

no asynchronous clock crossings

AXI‑Lite slave must share the same clock or use proper CDC logic

1.2 Reset
Recommended reset scheme:

active‑high synchronous reset

reset must be asserted long enough to clear internal FSMs

AXI‑Lite slave must follow the same reset domain

2. AXI‑Lite Bus Connection
The backend exposes the standard AXI‑Lite interface:

Write Address Channel: AW

Write Data Channel: W

Write Response Channel: B

Read Address Channel: AR

Read Data Channel: R

2.1 Requirements for AXI‑Lite Slave
The AXI‑Lite slave must support:

single‑beat write transactions

single‑beat read transactions

byte‑enable (WSTRB) semantics

synchronous behavior

Optional but recommended:

support for all AXI‑Lite sizes (byte, halfword, word)

registered outputs for timing stability

2.2 Unsupported AXI Features
AXI‑Lite does not support:

bursts

INCR mode

FIFO mode

WRAP mode

AXI QoS

AXI Region

AXI User signals

AXI IDs

These signals must be tied off or ignored by the slave.

3. RAM and Peripheral Integration
3.1 RAM Integration
For RAM‑based slaves:

use synchronous RAM

support byte‑enable (WSTRB)

ensure correct handling of partial writes

ensure address alignment rules are respected

Recommended:

implement RAM with registered outputs

support all AXI‑Lite sizes (8/16/32‑bit)

3.2 Peripheral Integration
For peripherals:

ensure address ranges are valid

ensure decode logic is deterministic

ensure WSTRB is supported (or documented as restricted)

Peripheral examples:

UART registers

SPI registers

GPIO blocks

control/status registers

Since AXI‑Lite is single‑beat:

no FIFO burst mode

no WRAP mode

no multi‑beat sequencing

4. Arbitration
If multiple masters exist in the system:

4.1 AXI‑Lite Arbiter Requirements
fair scheduling

no starvation

consistent arbitration across AW/W/B and AR/R

atomic commands must not be interrupted

4.2 Atomic Mode
If the parser issues an atomic command, the arbiter must:

prevent interleaving

guarantee exclusive access

preserve AXI‑Lite ordering rules

Atomic mode affects scheduling, not AXI‑Lite protocol behavior.

Since AXI‑Lite is single‑beat:

atomic sequences are simply uninterrupted sequences of single transfers

5. Parser Integration
The AXI‑Lite backend connects directly to the DexterLab parser core.

5.1 Required Signals
Connect:

t_cmd_out (parser → backend)

t_rsp_in (backend → parser)

5.2 Timing Requirements
parser must hold command valid until backend acknowledges

backend guarantees deterministic response timing

command interface is fully synchronous

5.3 Version Compatibility
Ensure:

parser core version matches release notes

backend version matches parser command semantics

6. Address Map (NEW)
The AXI‑Lite backend does not impose an address map.
Address mapping is defined by the SoC integrator.

Recommended:

group RAM regions

group peripheral regions

avoid aliasing between RAM and peripherals

ensure peripheral register windows are fixed and deterministic

A dedicated document (address_map.md) is recommended.

7. Integration Checklist (NEW)
Before integrating the backend, verify:

[ ] AXI‑Lite slave supports WSTRB

[ ] address alignment rules are respected

[ ] arbiter supports atomic mode

[ ] parser version matches backend version

[ ] reset domain is consistent

[ ] clock domain is consistent

[ ] RAM/peripheral address map is valid

8. Cross‑References (NEW)
This document is part of the AXI‑Lite backend documentation set:

axi_lite_architecture.md

axi_lite_architecture_diagrams.md

axi_lite_cmd_mapping.md

axi_lite_timing.md

axi_lite_errors.md

backend_axi_lite.md

9. Summary
The AXI‑Lite backend integrates cleanly into AXI‑Lite‑based SoC designs, supporting RAM, peripherals, and multi‑master systems.
With proper arbitration, address mapping, and AXI‑Lite‑compliant slaves, the backend provides deterministic, robust, and fully synchronous AXI‑Lite behavior.
