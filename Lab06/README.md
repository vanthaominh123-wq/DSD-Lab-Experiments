# Lab 06 - Multicycle MIPS Microprocessor

**DESIGN OF A MULTICYCLE MIPS MICROPROCESSOR ON AN FPGA KIT (DE2-115)**

Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) | Language: Verilog | Tools: Quartus Prime Lite 20.1, Icarus Verilog / ModelSim, GTKWave

## 1. Objectives

Lab 6 builds the multicycle MIPS processor of Lecture 11/12 (DDCA 7.4) from single blocks to a processor running on the DE2-115, in thirteen lab exercises: blocks (0-5), a datapath grown in three stages with the testbench acting as the controller (6-8), the controller FSM (9), integration and verification against a golden model (10), the processor on the kit (11), and a project in which a new instruction is added through the whole flow (12).
In this lab the code pack already contains the finished design modules and testbenches (src/, tb/, fpga/), so the work was: running and checking every simulation against the reference logs and the tables of the manual, doing every exercise and check question (each with a modified copy, never by editing src/ or tb/), building and compiling the FPGA projects for the DE2-115, and the Lab 12 project. I did not use any solution files; everything new is listed below.
- Figure I.1 - Design hierarchy of the two board top levels
./run_lab.sh all (the 19 testbenches of the code pack) - every line below is printed by the simulator; my logs were compared line by line with the reference logs in logs/: identical (only the leading spaces of two lines of tb_flopr / tb_flopenr differ).
- Own testbenches and the Lab 12 flow (sim/run_extra.sh):
All revisions: 0 errors, 0 critical warnings, no latch. The warnings are the usual benign ones: pins of the qsf that a top does not use (15705/171167), outputs stuck at 0 (LEDR17-10, HEX7-4 of the lab top: 13024), unused inputs (15714, 21074), the 3.3-V interface note (169177), the button / SW9 nets used as clocks without a constraint (332060: the step button of Lab 2/4/9 and cpu_clk of Lab 11 are generated clocks, exactly what the manual's note 'About the generated CPU clock' describes), and a memory file shorter than 64 words (10850, 127007: the rest is filled with 0). Fmax is reported for CLOCK_50 only (divider and debouncers); the CPU itself runs at 3 Hz or from the push button, so its timing is not critical. In ex11_cpu Quartus moved the two register-file read ports into M9K RAM (276020, 2 x 1024 bits = the 2 048 memory bits): the read addresses come straight from the IR register, so the IR can be absorbed as the RAM address register; the unified memory and the debug read port stay in logic.

## 2. Design specifications

Experiments carried out in this lab:

1. Lab Exercise 0 - Tools, Design Flow and the FPGA Kit
2. Lab Exercise 1 - Multiplexers, Sign Extension and Shift Left 2
3. flopr and flopenr
4. Lab Exercise 3 - ALU and ALU Decoder
5. Lab Exercise 4 - Register File
6. Lab Exercise 5 - Unified Instruction / Data Memory
7. the Fetch Path
8. R-type and addi
9. lw / sw, then beq / j
10. Lab Exercise 9 - The Main Controller FSM and the Controller
11. Integration and Test
12. Lab Exercise 11 - The Multicycle Processor on the FPGA Kit
13. Extend and Verify the Processor (ori)

- Target: DE2-115, 50 MHz clock (CLOCK_50); inputs from SW17-0 and KEY3-0, outputs on HEX7-0, LEDR17-0 and LEDG8-0.
- Pin assignments: `src/quartus/*.qsf` (one revision per experiment); timing constraints: `src/quartus/*.sdc`.

## 3. Design methodology

In this lab the code pack already contains the finished design modules and testbenches (src/, tb/, fpga/), so the work was: running and checking every simulation against the reference logs and the tables of the manual, doing every exercise and check question (each with a modified copy, never by editing src/ or tb/), building and compiling the FPGA projects for the DE2-115, and the Lab 12 project. I did not use any solution files; everything new is listed below.
Figure I.1 - Design hierarchy of the two board top levels

Flow used for every experiment: write the module in HDL -> self-checking testbench in simulation -> waveform check in GTKWave -> compile the board top level in Quartus -> program the DE2-115 over USB-Blaster (JTAG) -> fill the board test table and take photos.

## 4. Source code description

| File | Description |
|---|---|
| `src/alu.v` | alu: 32-bit ALU (same as Lecture 9) |
| `src/aludec.v` | aludec: ALU decoder - ALUOp from the main FSM + funct -> alucontrol |
| `src/controller.v` | controller: main FSM + ALU decoder + PC-enable logic |
| `src/datapath.v` | datapath: multicycle MIPS datapath - ONE memory, ONE ALU, |
| `src/dp_fetch.v` | dp_fetch: LAB 6 - datapath stage 1: the FETCH path only |
| `src/dp_mem.v` | dp_mem: LAB 8a - datapath stage 3: + lw and sw |
| `src/dp_rtype.v` | dp_rtype: LAB 7 - datapath stage 2: fetch + R-type + addi |
| `src/flopenr.v` | flopenr: WIDTH-bit register with asynchronous reset and ENABLE |
| `src/flopr.v` | flopr: WIDTH-bit register with asynchronous reset (A, B, Data, ALUOut) |
| `src/maindec.v` | maindec: main controller of the multicycle MIPS = a Moore FSM |
| `src/mem.v` | mem: ONE memory for instructions AND data, 64 words |
| `src/mips.v` | mips: multicycle MIPS processor = controller + datapath |
| `src/mux2.v` | mux2: 2-to-1 multiplexer, WIDTH bits |
| `src/mux3.v` | mux3: 3-to-1 multiplexer, WIDTH bits (PCSrc) |
| `src/mux4.v` | mux4: 4-to-1 multiplexer, WIDTH bits (ALUSrcB) |
| `src/regfile.v` | regfile: 32 x 32-bit register file, 2 read ports, 1 write port |
| `src/signext.v` | signext: 16-bit immediate -> 32 bits, copies the sign bit a[15] |
| `src/sl2.v` | sl2: shift left by 2 (multiply by 4) - word offset -> byte offset |
| `src/top.v` | top: multicycle processor + one unified memory |
| `src/bug/datapath_bug2.v` | datapath: multicycle MIPS datapath - ONE memory, ONE ALU, |
| `src/bug/maindec_bug1.v` | maindec: main controller of the multicycle MIPS = a Moore FSM |
| `src/ext_ce/cpu_board_ce.v` | cpu_board_ce: Lab 11 advanced exercise - cpu_board WITHOUT a generated clock |
| `src/ext_ce/datapath_dbg_ce.v` | datapath_dbg_ce (Lab 11 advanced: every register gets the clock enable en): datapath.v + DEBUG outputs for the |
| `src/ext_ce/flopenr_ce.v` | flopenr_ce: Lab 11 advanced - flopenr with a clock enable: loads only when en (CPU step) AND ld (PCEn / IRWrit |
| `src/ext_ce/flopr_ce.v` | flopr_ce: Lab 11 advanced - flopr with a CLOCK ENABLE (the whole CPU runs on CLOCK_50) |
| `src/ext_ce/maindec_ce.v` | maindec_ce (Lab 11 advanced: state register with clock enable): main controller of the multicycle MIPS = a Moo |
| `src/ext_ce/mem_dbg_ce.v` | mem_dbg_ce (Lab 11 advanced: write only when en): unified memory + a 2nd (debug) read port for the FPGA displa |
| `src/ext_ce/mips_dbg_ce.v` | mips_dbg_ce (Lab 11 advanced, clock enable en): the multicycle MIPS with debug outputs (LAB 11) |
| `src/ext_ce/regfile_dbg_ce.v` | regfile_dbg_ce (Lab 11 advanced: write only when en): register file + a 3rd (debug) read port for the FPGA dis |
| `src/ext_ce/tb_board_lab6_ce.v` | tb_board_lab6_ce: tb_board_lab6 on cpu_board_ce (Lab 11 advanced: clock enable); same checks |
| `src/ext_ce/top_de2_115_ce.v` | top_de2_115_ce: Lab 11 advanced - top_de2_115_prog with cpu_board_ce (one clock CLOCK_50 + clock enable) |
| `src/ext_ori/aludec.v` | aludec (ext_ori): ALUOp = 11 is NEW and means OR (for ori) |
| `src/ext_ori/controller.v` | controller (ext_ori): only the width of alusrcb changes (2 -> 3 bits) |
| `src/ext_ori/datapath.v` | datapath (ext_ori): NEW zero-extension unit and a 5-input ALUSrcB multiplexer |
| `src/ext_ori/datapath_dbg.v` | datapath_dbg (ext_ori: zero extension + mux5): datapath.v + DEBUG outputs for the FPGA display (LAB 11) |
| `src/ext_ori/maindec.v` | maindec (ext_ori): Lab 12 - main FSM extended with ori rt, rs, imm |
| `src/ext_ori/mips.v` | mips (ext_ori): controller + datapath, alusrcb is 3 bits |
| `src/ext_ori/mips_dbg.v` | mips_dbg (ext_ori, alusrcb 3 bits): the multicycle MIPS with debug outputs (LAB 11) |
| `src/ext_ori/mips_monitor_ori.v` | mips_monitor (ext_ori: S13 may write registers, ZeroImm only in S12, 14 states / 20 transitions): protocol che |
| `src/ext_ori/mux5.v` | mux5: 5-to-1 multiplexer (ext_ori: ALUSrcB with the new ZeroImm input) |
| `src/ext_ori/tb_maindec_ori.v` | tb_maindec_ori: Lab 12 - tb_maindec extended with the ori path S0 S1 S12 S13 |
| `src/ext_ori/mut/aludec_m4.v` | aludec (ext_ori): ALUOp = 11 is NEW and means OR (for ori) |
| `src/ext_ori/mut/datapath_m1.v` | datapath (ext_ori): NEW zero-extension unit and a 5-input ALUSrcB multiplexer |
| `src/ext_ori/mut/maindec_m2.v` | maindec (ext_ori): Lab 12 - main FSM extended with ori rt, rs, imm |
| `src/ext_ori/mut/maindec_m3.v` | maindec (ext_ori): Lab 12 - main FSM extended with ori rt, rs, imm |
| `src/fpga/cpu_board.v` | cpu_board: board-independent part of LAB 11 - the multicycle CPU on an FPGA kit |
| `src/fpga/datapath_dbg.v` | datapath_dbg: datapath.v + DEBUG outputs for the FPGA display (LAB 11) |
| `src/fpga/debounce.v` | debounce: synchronise a push button and accept a new level only when it has |
| `src/fpga/hex7seg.v` | hex7seg: hexadecimal digit -> seven segments, ACTIVE LOW (0 = segment on) |
| `src/fpga/lab_demos.v` | lab_demos: board-independent FPGA exercises of Labs 0-5 and 9 |
| `src/fpga/mem_dbg.v` | mem_dbg: unified memory + a 2nd (debug) read port for the FPGA display |
| `src/fpga/mips_dbg.v` | mips_dbg: the multicycle MIPS with debug outputs (LAB 11) |
| `src/fpga/regfile_dbg.v` | regfile_dbg: register file + a 3rd (debug) read port for the FPGA display |
| `src/fpga/top_basys3.v` | top_basys3: LAB 11 top level for the Digilent Basys 3 (Artix-7, 100 MHz) |
| `src/fpga/top_basys3_lab.v` | top_basys3_lab: Labs 0-5 and 9 on the Basys 3 - set LAB below |
| `src/fpga/top_de10lite.v` | top_de10lite: LAB 11 top level for the Terasic DE10-Lite (MAX 10, 50 MHz) |
| `src/fpga/top_de10lite_lab.v` | top_de10lite_lab: Labs 0-5 and 9 on the DE10-Lite - set LAB below |
| `src/fpga/top_de2_115.v` | top_de2_115: LAB 11 top level for the Terasic DE2-115 (Cyclone IV E, 50 MHz) |
| `src/fpga/top_de2_115_lab.v` | top_de2_115_lab: top level of the FPGA parts of Lab Exercises 0-5 and 9 |
| `src/fpga/top_de2_115_prog.v` | top_de2_115_prog: own addition = top_de2_115 (Lab 11) with the program file as a |

Testbenches (`testbench/`): `mips_monitor.v`, `tb_alu.v`, `tb_aludec.v`, `tb_board_lab6.v`, `tb_controller.v`, `tb_cpu_board.v`, `tb_dp_fetch.v`, `tb_dp_full.v`, `tb_dp_mem.v`, `tb_dp_rtype.v`, `tb_flopenr.v`, `tb_flopr.v`, `tb_lab_demos.v`, `tb_lab_tables.v`, `tb_maindec.v`, `tb_maindec_manual.v`, `tb_mem.v`, `tb_mux2.v`, `tb_mux3.v`, `tb_mux4.v`, `tb_regfile.v`, `tb_signext_sl2.v`, `tb_top.v`, `tb_top_manual.v`

## 5. Simulation procedure

The scripts are kept exactly as used in the lab project, where the folders are named `rtl/` (or `src/`), `tb/` and `sim/`. In this repository: design files -> `src/`, testbenches and run scripts -> `testbench/`, simulation outputs -> `simulation/`.

```sh
./run_lab.sh all                        # all testbenches of Lab Exercises 0-12
./run_lab.sh 7               # a single exercise
```

## 6. Simulation results

PASS lines collected from the simulation logs in `simulation/` (full logs and VCD files are in that folder; waveform screenshots are in `evidence/`).

```
alu: 16 vectors, 0 errors -> PASS
aludec: 0 errors -> PASS
board tables: 0 errors -> PASS
controller: 0 errors -> PASS
cpu_board: done LED = 1, 0 errors -> PASS
dp_fetch: 0 errors -> PASS
dp_full: 0 errors -> PASS
dp_mem: 34 cycles, 0 errors -> PASS
dp_rtype: 32 cycles, 0 errors -> PASS
flopenr: 0 errors -> PASS
flopr: 0 errors -> PASS
lab demos: 0 errors -> PASS
lab tables: 35 rows, 0 errors -> PASS
maindec FSM: 0 errors -> PASS
mem: 0 errors -> PASS
mux2: 512 tests, 0 errors -> PASS
mux3: 16384 tests, 0 errors -> PASS
mux4: 262144 tests, 0 errors -> PASS
regfile: 0 errors -> PASS
signext + sl2: 65536 tests, 0 errors -> PASS
0 errors -> PASS: all instructions work
maindec FSM (ori): 0 errors -> PASS
ori_test               0 errors -> PASS: all instructions work
reg_main               0 errors -> PASS: all instructions work
reg_rtype              0 errors -> PASS: all instructions work
reg_memtest            0 errors -> PASS: all instructions work
reg_fpga               0 errors -> PASS: all instructions work
reg_myprog             0 errors -> PASS: all instructions work
```

## 7. Hardware implementation results

Quartus compilation summary (from the report):

| Revision | Logic elements | Registers | Memory bits | Pins | Fmax (Slow 85C, clock) | Errors / crit. / warnings |
|---|---|---|---|---|---|---|
| ex00_tools | 17 | 0 | 0 | 95 | - (no clock path) | 0 / 0 / 73 |
| ex01_mux4 | 7 | 0 | 0 | 95 | - (no clock path) | 0 / 0 / 95 |
| ex02_flopenr | 78 | 52 | 0 | 95 | 331.02 MHz (CLOCK_50) | 0 / 0 / 82 |
| ex03_alu | 29 | 0 | 0 | 95 | - (no clock path) | 0 / 0 / 79 |
| ex04_regfile | 268 | 182 | 0 | 95 | 346.5 MHz (CLOCK_50) | 0 / 0 / 90 |
| ex05_mem | 77 | 0 | 0 | 95 | - (no clock path) | 0 / 0 / 74 |
| ex09_fsm | 95 | 48 | 0 | 95 | 301.2 MHz (CLOCK_50) | 0 / 0 / 76 |
| ex11_cpu | 4,924 | 3521 | 2,048 | 95 | 237.53 MHz (CLOCK_50) | 0 / 0 / 48 |
| ex11_memtest | 4,876 | 3521 | 2,048 | 95 | 294.64 MHz (CLOCK_50) | 0 / 0 / 48 |
| ex12_ori | 4,930 | 3521 | 2,048 | 95 | 237.14 MHz (CLOCK_50) | 0 / 0 / 48 |
| ex11_ce | 4,939 | 3522 | 2,048 | 95 | 66.64 MHz (CLOCK_50) | 0 / 0 / 42 |

Quartus reports (fit/map/sta summaries, pin files): `evidence/quartus/` (`ex00_tools.fit.summary`, `ex00_tools.flow.rpt`, `ex00_tools.map.summary`, `ex00_tools.pin`, `ex00_tools.sta.summary`, `ex01_mux4.fit.summary`, `ex01_mux4.flow.rpt`, `ex01_mux4.map.summary` ...)

Board photos and screenshots (`evidence/`):

<img src="evidence/E0_3_ex00.jpg" width="260">
<img src="evidence/E11_3_step.jpg" width="260">
<img src="evidence/E11_4_run.jpg" width="260">
<img src="evidence/E12_5_ori.jpg" width="260">
<img src="evidence/E1_3_ex01.jpg" width="260">
<img src="evidence/E2_3_ex02.jpg" width="260">

All 47 evidence images: [evidence/](evidence/)

Block diagrams: [datapath_stages.png](evidence/diagrams/datapath_stages.png), [fsm.png](evidence/diagrams/fsm.png), [hierarchy.png](evidence/diagrams/hierarchy.png)

## 8. Problems encountered and solutions

What I learned. The incremental datapath (testbench as controller) made the controller almost trivial: the control words of Lab 7-8 became the output table of maindec unchanged. The experiments showed what each part of the verification is worth: the monitor named bug 2 one cycle after it happened, the golden model named bug 1 at the first wrong instruction, and mutation testing showed that a directed test can look complete and still miss a wrong ALU operation (M2) - a test must contain inputs for which the wrong design gives a different answer.
Still to do on the board (by the student): the Observed columns, the photos in the evidence boxes, the cover fields and the TA checkpoints. Pin assignments: fpga/de2_115.qsf of the lab pack (identical to the Terasic pin list used in Lab 5).

## 9. Conclusion

All 19 testbenches of the code pack pass and reproduce the reference logs; every row of the board tables of Lab Exercises 0-5, 9 and 11 was reproduced in simulation on the same modules that run on the FPGA; the 10 Quartus revisions compile with 0 errors and no critical warning. The multicycle processor runs the typical program in 62 cycles (CPI 3.875), and the ori extension went through the whole RTL flow: tables, Verilog, unit test, golden model, directed test, monitor, coverage, regression and mutation testing.

## 10. Laboratory report

- [report/LAB6_DSD_EEEEIU22097_VANTHAOMINH.pdf](report/LAB6_DSD_EEEEIU22097_VANTHAOMINH.pdf)
