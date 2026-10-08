DexterLab AXI‑Lite Backend — Change Log
Entries are listed from newest to oldest.

[1.0.0] – 2026‑10‑08
Added
Initial public release of the AXI‑Lite backend.

Complete AXI‑Lite RTL implementation:

Single‑beat write transactions (AW, W, B)

Single‑beat read transactions (AR, R)

AXI‑Lite handshake behavior (VALID/READY)

Byte‑enable propagation (WSTRB)

Deterministic response handling

Integration with DexterLab parser core:

Compatible with parser_core v1.1.0

Backward‑compatible with parser_core v1.0.0

Full AXI‑Lite testbench (tb_axi_lite.vhd) including:

AXI‑Lite slave model

RAM model for read/write validation

parser command generator

monitors and scoreboard

GHDL simulation environment:

Makefile automation

waveform generation (ghw, vcd, fst)

debug logging support

Vivado/XSIM simulation environment:

xvhdl/xelab/xsim flow

GUI waveform viewer

cleanup automation

Complete documentation under docs/:

AXI‑Lite backend overview

AXI‑Lite architecture

AXI‑Lite command mapping

AXI‑Lite timing & handshake rules

AXI‑Lite error model

AXI‑Lite integration guide

simulation guides (GHDL and Vivado)

testbench architecture

quickstart guide

documentation index

address map guidelines

arbiter specification (for multi‑master systems)

Notes
AXI‑Lite is a simplified subset of AXI‑Full:

no bursts

no FIFO mode

no WRAP mode

no multi‑beat sequencing

The backend RTL is stable and validated through both GHDL and Vivado simulations.

This release aligns AXI‑Lite with the DexterLab 2026 documentation ecosystem.
