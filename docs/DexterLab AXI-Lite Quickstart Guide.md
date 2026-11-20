# DexterLab AXI-Lite Quickstart Guide

Version: 1.1.0

This guide provides a rapid introduction to integrating, simulating, and validating the DexterLab AXI-Lite backend.

It is intended for:

- FPGA developers
- Verification engineers
- Hardware integrators
- First-time users of the AXI-Lite backend

For detailed information, refer to the complete AXI-Lite documentation suite.

---

# 1. What the Backend Does

The AXI-Lite backend converts protocol-independent DexterLab commands into AXI-Lite bus transactions.

Supported features include:

```text
Single Transfers

BURST Operations

FIFO Operations

WRAP Operations

WSTRB Propagation

AXI-Lite Response Handling

Command Completion Reporting
```

The backend operates within the standard DexterLab architecture:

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

---

# 2. AXI-Lite Command Sequencing

AXI-Lite does not support native burst transactions.

To preserve compatibility with the complete DexterLab command set, the backend internally sequences multibeat commands into deterministic AXI-Lite single-beat accesses.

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
BURST_WRITE

Address = 0x1000

Length  = 4
```

becomes:

```text
WRITE 0x1000

WRITE 0x1004

WRITE 0x1008

WRITE 0x100C
```

at the AXI-Lite interface.

The parser remains unaware of the selected backend implementation.

---

# 3. Minimal Integration

## Required Interfaces

Connect the standard DexterLab interfaces:

```text
t_cmd_out
t_rsp_out
t_rsp_in
```

and connect the AXI-Lite interface:

```text
AW Channel

W Channel

B Channel

AR Channel

R Channel
```

---

## Clock and Reset

Recommended configuration:

```text
Single Clock Domain

Active-High Synchronous Reset
```

Requirements:

- All backend logic uses the same clock.
- AXI-Lite slave should use the same clock.
- Reset must clear all backend state machines.

---

# 4. Command Flow

A typical command execution sequence is:

```text
Command Accepted
        |
        v
Command Sequencing
        |
        v
AXI-Lite Transfers Generated
        |
        v
Responses Collected
        |
        v
Response Published
        |
        v
rsp_end_cmd
```

A command is not considered complete until:

```text
rsp_end_cmd
```

has been generated.

---

# 5. Running GHDL Simulation

Simulation directory:

```text
parser_axi_lite/sim/ghdl
```

Typical workflow:

```bash
make all
```

Compile, elaborate, and run the simulation.

```bash
make sim
```

Run the simulation.

```bash
make simwave
```

Run the simulation and automatically open GTKWave.

```bash
make wave
```

Open the generated waveform manually.

---

# 6. Running Vivado / XSIM Simulation

Simulation directory:

```text
parser_axi_lite/sim/vivado
```

Initialize the Vivado environment:

```cmd
xsim_env.bat
```

Run the simulation:

```bash
make xsim
```

Open the GUI:

```bash
make xsim_gui
```

This launches the Vivado waveform viewer for protocol-level debugging.

---

# 7. Recommended First Tests

Verify basic functionality before attempting full integration.

Recommended sequence:

```text
READ

WRITE

BURST_READ

BURST_WRITE

FIFO_READ

FIFO_WRITE

WRAP_READ

WRAP_WRITE
```

Then verify:

```text
WSTRB Operations

Error Reporting

Timeout Handling

rsp_end_cmd Generation
```

---

# 8. Debug Logging

Debug messages are controlled through:

```vhdl
ENABLE_DEBUG_LOG
```

defined in:

```text
cmd_cfg.vhd
```

Enable debug logging:

```vhdl
constant ENABLE_DEBUG_LOG : boolean := true;
```

Recommended usage:

```text
true  -> Interactive Debugging

false -> Regression Testing
```

---

# 9. Waveform Signals to Monitor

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

## AXI-Lite Write Interface

```text
AWVALID
AWREADY

WVALID
WREADY

BVALID
BREADY
```

---

## AXI-Lite Read Interface

```text
ARVALID
ARREADY

RVALID
RREADY
```

---

# 10. Recommended Reading Order

After completing the quickstart, continue with:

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

# 11. Troubleshooting

If simulation does not behave as expected, verify:

```text
Clock Configuration

Reset Behavior

AXI-Lite Slave Connections

BURST Sequencing

FIFO Sequencing

WRAP Sequencing

WSTRB Handling

Response Routing

rsp_end_cmd Generation
```

Review:

```text
DexterLab AXI-Lite Error Model.md

DexterLab AXI-Lite Timing Specification.md
```

for protocol-specific details.

---

# 12. Summary

This quickstart provides the essential steps needed to:

- Integrate the AXI-Lite backend
- Run simulations
- Debug AXI-Lite transactions
- Validate command sequencing
- Verify response handling
- Verify command completion

Although AXI-Lite supports only single-beat protocol transactions, the backend preserves compatibility with the complete DexterLab command architecture through deterministic internal sequencing of multibeat commands.

The AXI-Lite backend therefore provides a complete AXI-Lite execution layer for the DexterLab ecosystem.

---

# End of Document
