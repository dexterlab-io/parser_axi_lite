AXI‑Lite Error Model
DexterLab Documentation Suite — 2026 Edition

This document describes all backend‑specific error conditions and how they map to parser response codes.
It complements the AXI‑Lite response mapping described in:

axi_lite_cmd_mapping.md

axi_lite_architecture.md

backend_axi_lite.md

AXI‑Lite is a single‑beat, non‑bursting protocol.
Therefore, all burst‑related error classes from AXI‑Full are not applicable to the AXI‑Lite backend.

1. Alignment Errors
Triggered when:

the address is not aligned to the AXI‑Lite data width

the parser issues a misaligned command (before expansion)

Parser response:

Codice
ERR_ALIGN
Notes:

Alignment is checked before issuing AW/AR.

Misalignment prevents the transaction from starting.

AXI‑Lite has no burst alignment rules; only single‑beat alignment applies.

2. Parser Burst Expansion Errors (NEW)
Although AXI‑Lite does not support bursts, the parser does.
If the parser receives a burst command (INCR, FIFO, WRAP) with invalid parameters, the error is detected before expansion.

Triggered when:

burst length is zero

burst type is unsupported

burst parameters violate parser constraints

WRAP burst length is not a power of two

FIFO burst is inconsistent with command parameters

Parser response:

Codice
ERR_INVALID_BURST
Notes:

The AXI‑Lite backend never sees burst commands.

All burst‑related validation happens in the parser.

Expanded commands are always valid AXI‑Lite single‑beat operations.

3. Unsupported Size
Triggered when:

the data size does not match the AXI‑Lite data width

the parser requests a size not supported by the backend

Parser response:

Codice
ERR_SIZE
Notes:

AXI‑Lite supports only fixed data width (e.g., 32‑bit).

Narrow or wide accesses are not supported.

4. Atomic Mode Violation
Triggered when:

an atomic command is interrupted by the arbiter

illegal interleaving is detected

another master attempts to access the backend during an atomic sequence

Parser response:

Codice
ERR_ATOMIC
Notes:

Atomic mode affects scheduling, not AXI‑Lite protocol behavior.

Since AXI‑Lite is single‑beat, atomic sequences are simply uninterrupted sequences of single transfers.

5. AXI Slave Errors
AXI‑Lite responses:

SLVERR

DECERR

Parser response:

Codice
ERR_BACKEND
Notes:

These errors originate from the AXI‑Lite slave.

The backend does not modify AXI error semantics.

The Response Handler maps AXI errors to parser error codes.

6. Removed Error Classes (AXI‑Full Only)
The following AXI‑Full error classes do not exist in AXI‑Lite:

Burst length errors

Wrap boundary errors

FIFO burst errors

Beat counter errors

Wrap mask errors

Multi‑beat sequencing errors

Reason:

AXI‑Lite does not support bursts, FIFO mode, WRAP mode, or multi‑beat transfers.
All burst‑related semantics are handled by the parser before expansion.

7. Error Priority
Errors are resolved in the following priority order:

Alignment errors

Parser burst expansion errors

Unsupported size

Atomic mode violations

AXI slave errors

This ensures deterministic behavior across all backend operations.

8. Summary
The AXI‑Lite backend provides deterministic error reporting for all AXI‑Lite violations and backend‑specific constraints.
Burst‑related errors are handled entirely by the parser before expansion.
Errors are detected early (during command decode) or during execution (address phase, data phase, response handling), ensuring robust and predictable behavior.
