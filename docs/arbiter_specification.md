AXI‑Lite Arbiter Specification
DexterLab Documentation Suite — 2026 Edition

This document defines arbitration rules for multi‑master systems using the AXI‑Lite backend.

1. Arbitration Requirements
AXI‑Lite is a single‑beat, non‑bursting, non‑pipelined protocol.
Arbitration is therefore simpler than AXI‑Full.

Requirements:

fair scheduling

no starvation

consistent arbitration across AW/W/B and AR/R

optional support for atomic commands (parser‑driven)

AXI‑Lite does not require:

burst‑level ordering

multi‑beat channel synchronization

WLAST/RLAST alignment

FIFO or WRAP sequencing

2. Atomic Mode
If the parser sets:

Codice
cmd_atomic = 1
the arbiter must:

prevent interleaving between masters

grant exclusive access to the backend

preserve AXI‑Lite ordering rules (single‑beat)

Atomic mode affects scheduling, not AXI‑Lite protocol behavior.

Since AXI‑Lite is single‑beat:

atomic sequences are simply uninterrupted sequences of single transfers

no burst‑level locking is required

3. Channel Consistency
Even though AXI‑Lite is simpler than AXI‑Full, the arbiter must ensure:

AW and W channels are not separated

AR and R channels are not separated

B and R responses are delivered to the correct master

no reordering of responses

Because AXI‑Lite is single‑beat:

AW/W/B form one atomic write operation

AR/R form one atomic read operation

ordering is trivial but must be preserved

4. Recommended Arbitration Policies
Any of the following policies are valid:

round‑robin

weighted round‑robin

fixed priority (with starvation protection)

Since AXI‑Lite has no bursts:

arbitration granularity is one AXI‑Lite transaction

no burst‑level fairness rules are required

5. Summary
The arbiter ensures correct multi‑master behavior for AXI‑Lite systems by:

preserving single‑beat ordering

preventing interleaving during atomic sequences

maintaining channel consistency

delivering responses to the correct master

AXI‑Lite arbitration is significantly simpler than AXI‑Full due to the absence of bursts, FIFO mode, WRAP mode, and multi‑beat sequencing.
