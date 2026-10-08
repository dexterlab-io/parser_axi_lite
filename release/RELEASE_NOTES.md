DexterLab AXI‑Lite Backend — Release Notes
Version: 1.0.0  
Date: 2026‑10‑08

Overview
Release 1.0.0 introduces the first standalone version of the DexterLab AXI‑Lite backend.
The backend provides a complete hardware engine for translating parser commands into AXI‑Lite bus transactions, supporting single‑beat reads and writes, byte‑enable propagation, and fully AXI‑Lite‑compliant handshake behavior.

This release includes the full RTL implementation, complete documentation suite, and both GHDL and Vivado simulation environments.

Key Features
AXI‑Lite RTL Backend
Single‑beat write transactions (AW, W, B)

Single‑beat read transactions (AR, R)

AXI‑Lite handshake behavior (VALID/READY)

Byte‑enable propagation (WSTRB)

Deterministic response handling

Fully synchronous design

Parser Integration
Compatible with parser_core v1.1.0

Backward‑compatible with parser_core v1.0.0

Direct connection to t_cmd_out and t_rsp_in

No wrapper required

Testbench and Simulation
Complete AXI‑Lite testbench (tb_axi_lite.vhd)

AXI‑Lite slave model

RAM model for read/write validation

parser command generator

monitors and scoreboard

GHDL Simulation
Makefile automation

waveform generation (ghw, vcd, fst)

debug logging support

Vivado/XSIM Simulation
xvhdl/xelab/xsim flow

batch and GUI simulation

waveform database (.wdb)

cleanup automation

Documentation
Included under docs/:

AXI‑Lite Backend Overview

AXI‑Lite Architecture

AXI‑Lite Command Mapping

AXI‑Lite Timing & Handshake Rules

AXI‑Lite Error Model

AXI‑Lite Integration Guide

Testbench Architecture

Quickstart Guide

Documentation Index

Address Map Guidelines

Arbiter Specification (for multi‑master systems)

Simulation Guides (GHDL and Vivado)

All documentation follows the DexterLab Documentation Suite 2026 structure.

Stability and Validation
The AXI‑Lite backend RTL has been fully validated through:

complete GHDL simulation

complete Vivado/XSIM simulation

write/read channel tests

WSTRB propagation tests

parser integration tests

error‑handling tests

The backend is stable and ready for integration into SoC designs, educational projects, and research environments.

Known Limitations
AXI‑Lite does not support bursts

No FIFO mode

No WRAP mode

No multi‑beat sequencing

No AXI QoS, region, or user signals

Single‑master configuration only

Error reporting limited to parser response codes

Future Work
AXI‑Full backend (already released)

AHB‑Lite backend

TileLink‑UL Lite backend

Multi‑master arbitration enhancements

Extended AXI‑Lite diagnostics

Summary
Release 1.0.0 delivers a complete, stable, and fully documented AXI‑Lite backend for the DexterLab parser system.
It is ready for integration, simulation, and further development, and aligns with the DexterLab 2026 documentation ecosystem.
