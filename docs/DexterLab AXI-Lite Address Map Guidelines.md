# DexterLab AXI-Lite Address Map Guidelines

Version: 1.1.0

This document provides recommended guidelines for defining AXI-Lite address maps used with the DexterLab AXI-Lite backend.

The AXI-Lite backend itself does not impose any address-map restrictions.

Address mapping remains the responsibility of the system integrator.

These recommendations help ensure correct behavior for:

- Single transfers
- Sequenced multibeat commands
- FIFO-style transactions
- WRAP-style transactions
- Peripheral accesses

---

# 1. General Principles

Recommended address maps should provide:

- Deterministic address decoding
- Clear separation between memory and peripherals
- Proper AXI alignment
- Safe command sequencing

Recommended address space organization:

```text
Memory Regions

Peripheral Regions

FIFO Regions
```

---

# 2. RAM Regions

The AXI-Lite backend accesses RAM through single-beat AXI-Lite transactions.

Recommended RAM characteristics:

- Contiguous address ranges
- Word alignment
- Deterministic decoding
- WSTRB support
- Support for sequenced accesses

Example:

```text
0x0000_0000 - 0x0000_FFFF   RAM0

0x0001_0000 - 0x0001_FFFF   RAM1
```

Recommended:

- Registered outputs
- Partial-write support
- Deterministic latency

---

# 3. Peripheral Regions

AXI-Lite peripherals typically expose:

```text
Control Registers

Status Registers

Configuration Registers

Small Memory-Mapped Windows
```

Recommended characteristics:

- Fixed regions
- Non-overlapping addresses
- Deterministic decoding
- Clearly documented register map

Example:

```text
0x4000_0000   UART Registers

0x4000_1000   SPI Registers

0x4000_2000   GPIO Registers
```

---

# 4. FIFO Regions

FIFO-based peripherals should expose fixed addresses.

Example:

```text
0x5000_0000   UART TX FIFO

0x5000_0010   UART RX FIFO
```

The backend supports:

```text
FIFO_READ

FIFO_WRITE
```

through command sequencing.

The peripheral address remains constant while the backend generates multiple AXI-Lite accesses.

---

# 5. Sequenced Multibeat Commands

AXI-Lite does not support native burst transactions.

The backend preserves compatibility with the complete DexterLab command set by converting multibeat commands into deterministic sequences of AXI-Lite single-beat transfers.

Supported command types include:

```text
BURST_READ
BURST_WRITE

FIFO_READ
FIFO_WRITE

WRAP_READ
WRAP_WRITE
```

Address generation remains consistent with the original command semantics:

```text
BURST -> Incrementing Address

FIFO  -> Constant Address

WRAP  -> Wrapped Address Sequence
```

while AXI-Lite traffic remains single-beat.

---

# 6. Address Sequencing Guidelines

For optimal operation:

- Use contiguous RAM regions
- Avoid excessive address fragmentation
- Keep related resources together
- Reserve fixed FIFO regions where possible

Recommended:

```text
Good

0x0000_0000 - 0x000F_FFFF Memory
```

Avoid:

```text
Memory fragmented across many disconnected regions
```

---

# 7. WSTRB Considerations

AXI-Lite supports byte-enable writes using:

```text
WSTRB
```

Recommended implementation:

- Support partial writes
- Preserve unaffected bytes
- Document unsupported WSTRB combinations

Examples:

```text
Byte Write

Halfword Write

Word Write
```

where supported by the peripheral or memory subsystem.

---

# 8. Reserved Regions

Recommended address map structure:

```text
Memory Region

Peripheral Region

FIFO Region

Reserved Expansion Region
```

This simplifies future SoC growth and maintenance.

---

# 9. Related Documentation

See:

```text
DexterLab AXI-Lite Integration Guide.md

DexterLab AXI-Lite Command Mapping.md

DexterLab AXI-Lite Timing Specification.md

DexterLab AXI-Lite Architecture.md
```

---

# 10. Summary

The AXI-Lite backend does not impose an address map.

Address assignment remains the responsibility of the system integrator.

Following these guidelines improves:

- Address decoding
- Peripheral integration
- WSTRB handling
- Command sequencing efficiency
- Long-term maintainability

while ensuring correct operation of the AXI-Lite backend and the complete DexterLab command set.

---

# End of Document
