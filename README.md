# VLSI Design course project: Kogge-Stone CLA, SIMD 8-bit adder, Verilog/FPGA
Mohammed Rehan C, 2025102051. TSMC 180 nm (`../TSMC_180nm.txt`), MAGIC tech `layout/SCN6M_DEEP.09.tech27`, VDD = 1.8 V.
Report: `../MohammedRehanC_2025102051.pdf`.

| Folder | Contents |
|---|---|
| `phase1/` | Part I netlists: gate cells `cells.sp`, 4-bit adder and registered circuit `ks4.sp`, extracted-layout models `ks4_post.sp` / `tspc_post.sp`, testbenches `tb_*.sp` (schematic and `_post` = post-layout) |
| `phase2/` | Part II netlists: `ks8.sp` (SIMD and baseline 8-bit adders), `simd8_post.sp` / `base8_post.sp` (extracted) |
| `layout/` | MAGIC layout: `cells/` and `blocks/` (`.mag`), `extracted/` (extracted SPICE), `lvs/` (netgen LVS results) |
| `verilog/` | Part III.1: `ks4.v`, `simd8.v` and testbenches |
| `fpga/` | Part III.2: `fpga_top.v`, `boolean.xdc` (RealDigital Boolean, xc7s50csga324-1), Vivado scripts, Yosys log, oscilloscope captures in `scope/` |

SPICE: `cd phase1 && ngspice tb_q9_critical_post.sp`.
Verilog: `cd verilog && iverilog -o tb simd8.v tb_simd8.v && vvp tb`.
Layout: `cd layout && magic -T SCN6M_DEEP.09.tech27`, then `addpath cells; addpath blocks; load KS4_REG`.
Vivado: create an empty RTL project, then `source <path>/fpga/vivado_project.tcl` in the Tcl console.
