AXI‑Lite Address Map Guidelines
DexterLab Documentation Suite — 2026 Edition

This document provides recommended guidelines for defining the address map used with the AXI‑Lite backend.

1. RAM Regions
AXI‑Lite supports single‑beat read and write operations.
Recommended RAM region guidelines:

contiguous address ranges

aligned to natural word boundaries (4 bytes)

deterministic decode logic

support for WSTRB (byte‑enable writes)

Example:

Codice
0x0000_0000 – 0x0000_FFFF   RAM0
0x0001_0000 – 0x0001_FFFF   RAM1
2. Peripheral Regions
AXI‑Lite peripherals typically expose:

control/status registers

configuration registers

small memory‑mapped windows

Recommended:

fixed, non‑overlapping address ranges

deterministic decode

avoid aliasing between RAM and peripherals

Example:

Codice
0x4000_0000   UART Registers
0x4000_1000   SPI Registers
3. AXI‑Lite Constraints
AXI‑Lite does not support:

bursts

FIFO mode

WRAP mode

multi‑beat transfers

boundary‑crossing rules

Therefore:

each address corresponds to exactly one read or write

address increment logic is external to the backend

peripherals must respond to single‑beat AXI‑Lite accesses only

4. WSTRB Considerations
AXI‑Lite supports byte‑enable writes through WSTRB.

Guidelines:

RAM and peripherals should implement partial writes

undefined behavior should be avoided for unsupported byte lanes

peripherals may restrict WSTRB usage (document this clearly)

5. Summary
The AXI‑Lite backend does not impose an address map; these guidelines ensure correct integration with RAM and peripherals in a single‑beat AXI‑Lite environment.
