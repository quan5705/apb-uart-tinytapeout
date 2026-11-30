# APB UART — Tiny Tapeout

RTL top: `tt_um_hust_apb_uart`. Clock: 25 MHz. PDK: sky130A. Sources match the restored B0 baseline recorded in `RTL_B0_SHA256.json`.

This repository runs the official Tiny Tapeout template GDS workflow for post-route timing analysis (course HD-STA step 7). `tiles: 1x1` is the initial template setting; placement feasibility must be checked in the actual run. Record the actual flow/PDK version because the template revision may differ from the teacher reference.

After the `gds` job finishes, download `GDS_logs` and locate `runs/wokwi/final/metrics.json`. Record setup WS for nom_ss_100C_1v60, worst hold WS across corners, DRV counts, cell area and power. Do not substitute pre-route metrics for final metrics.

The included test is a small Verilog integration check, not the full UART testplan. See `docs/info.md`.
