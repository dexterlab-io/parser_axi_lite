DexterLab AXI‑Lite Backend
Version: 1.0.0
Release Date: 2026‑10‑08
Parser Core Version: parser_core v1.1.0
Status: Stable

Notes
This version introduces the first standalone release of the DexterLab AXI‑Lite backend.
The backend provides a complete AXI‑Lite execution engine with:

single‑beat write transactions (AW, W, B)

single‑beat read transactions (AR, R)

AXI‑Lite VALID/READY handshake behavior

byte‑enable propagation (WSTRB)

deterministic response handling

full integration with the DexterLab parser core

The RTL backend is stable and fully validated through both GHDL and Vivado/XSIM simulation environments.

Documentation, simulation guides, and release packaging follow the DexterLab 2026 Documentation Suite structure.

Previous Version
Version: —
Release Date: —
Parser Core Version: —
Status: —

(This is the first public release of the AXI‑Lite backend.)
