# DexterLab AXI-Lite Backend — Change Log

Entries are listed from newest to oldest.

---

# [1.2.0] – 2026-12-12

## Changed

### Ecosystem Alignment

Aligned the AXI-Lite backend with the current DexterLab Parser v1.3.0 ecosystem.

No RTL behavioral changes were introduced.

The AXI-Lite execution model remains unchanged.

---

### Documentation

Documentation updated and reviewed for consistency with:

```text
DexterLab Parser v1.3.0

Current Documentation Standards

Current Release Packaging Structure
```

Updated areas include:

```text
Version Documentation

Release Notes

Change Log

Compatibility References
```

---

### Validation

Validation activities were repeated using the current DexterLab ecosystem.

Verification coverage includes:

```text
Single Transfers

Burst Emulation

FIFO Emulation

WRAP Emulation

WSTRB Handling

Response Generation

Error Reporting

Timeout Handling

Command Completion
```

Validation performed using:

```text
GHDL

Vivado / XSIM
```

---

## Compatibility

Compatible with:

```text
DexterLab Parser v1.3.0
```

No command-file migration required.

No RTL migration required.

Existing simulations remain compatible.

---

## Notes

This release focuses on ecosystem consistency, documentation maintenance, validation refresh, and long-term compatibility.

Behavior of the AXI-Lite backend is unchanged from version 1.1.0.

---

# [1.1.0] – 2026-10-08

## Added

Alignment with the DexterLab Parser v1.1.0 architecture.

Support for the standardized DexterLab response model:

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

Support for protected command sequences through:

```text
cmd_lock
```

handled by the Arbiter layer.

Documentation suite updated to the DexterLab v1.1.0 standard.

---

## Changed

AXI-Lite backend now supports the complete DexterLab multibeat command set through internal transaction sequencing.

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

Since AXI-Lite does not support native bursts, multibeat commands are executed as a sequence of AXI-Lite single-beat transactions.

Example:

```text
BURST_WRITE (Length = 4)

        ↓

WRITE Beat 0

WRITE Beat 1

WRITE Beat 2

WRITE Beat 3
```

Documentation updated to reflect:

```text
Command Sequencing Model

Updated Error Model

Updated Timing Model

Command Completion through rsp_end_cmd
```

---

## Validation

Verification coverage includes:

```text
Single Transfers

Burst Emulation

FIFO Emulation

WRAP Emulation

WSTRB Handling

Error Reporting

Timeout Handling

Command Completion
```

Validation performed using:

```text
GHDL

Vivado / XSIM
```

---

# [1.0.0] – 2026-10-08

## Added

Initial public release of the AXI-Lite backend.

Complete AXI-Lite RTL implementation:

```text
Single-Beat Write Transactions (AW, W, B)

Single-Beat Read Transactions (AR, R)

VALID / READY Handshake Handling

WSTRB Propagation

Deterministic Response Handling
```

Integration with:

```text
DexterLab Parser v1.0.x
```

Initial verification environment including:

```text
AXI-Lite Slave Model

RAM Model

Command Generator

Monitors

Scoreboard
```

Simulation support:

```text
GHDL

Vivado / XSIM
```

Initial documentation suite created.

---

## Notes

AXI-Lite follows the AXI-Lite protocol limitations:

```text
No Native Bursts

No AWLEN

No ARLEN

No WLAST

No RLAST
```

These protocol limitations are abstracted by the backend beginning with version 1.1.0 through command sequencing and multibeat emulation.

---

# End of Document
