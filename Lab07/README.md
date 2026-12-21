# Lab 07 - Pipelined MIPS Processor

**DESIGN OF A PIPELINED MIPS PROCESSOR ON AN FPGA KIT (DE2-115)**

Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) | Language: Verilog | Tools: Quartus Prime Lite 20.1, Icarus Verilog / ModelSim, GTKWave

## 1. Objectives

Lab 7 builds the five-stage pipelined MIPS processor of Lecture 13 (Harris & Harris 7.5) in thirteen lab exercises: the building blocks (1-4), the datapath one stage at a time (5-8), the hazard unit in three steps - forwarding, load-use stall, branches and jumps in Decode (9-11) - verification with a regression and fault injection (12), and the processor on the FPGA kit, clocked by a push button (13).
The code pack is complete (src/, steps/, tb/, prog/, fpga/), but its board files are for the DE10-Lite and the Basys 3 only. The work was therefore: running every simulation and comparing it with the reference logs and the tables of the manual, answering every home exercise and check question, doing every 'change the code and run again' exercise on a copy (src/, steps/ and tb/ are never edited), the three Lab 12 exercises, and porting Lab 13 (and the board parts of Labs 1-4) to the DE2-115 with my own top levels, testbenches and Quartus project. I did not use any solution files.
- Figure I.1 - The five stages and the lab exercise that adds each part (own drawing)
- Figure I.2 - Hierarchy of the two DE2-115 top levels
./run_lab.sh all runs the 13 labs of the code pack. My logs (sim/logs/labNN.log) were compared line by line with the reference logs in logs/: identical, except (a) the newer Icarus prints 'WARNING ... $readmemh: Not enough words' for hex files shorter than the memory (filtered), and (b) Lab 12 lint: Verilator is not installed on this PC (see Lab Exercise 12).
- Own testbenches, exercises and checks (sim/run_extra.sh):

## 2. Design specifications

Experiments carried out in this lab:

1. Lab Exercise 1 - Pipeline Registers
2. Lab Exercise 2 - Multiplexers, Adder, Sign Extension and Comparator
3. Lab Exercise 3 - ALU and Register File
4. Lab Exercise 4 - The Pipelined Control Unit
5. Lab Exercise 5 - The Fetch Stage
6. Lab Exercise 6 - Adding the Decode Stage
7. Lab Exercise 7 - Adding the Execute Stage and the Control Unit
8. Lab Exercise 8 - Adding the Memory and Writeback Stages
9. Lab Exercise 9 - Forwarding
10. Lab Exercise 10 - The Load-Use Stall
11. the Complete Processor
12. Lab Exercise 12 - Verification of the Complete Processor
13. Lab Exercise 13 - The Pipelined Processor on the FPGA Kit

- Target: DE2-115, 50 MHz clock (CLOCK_50); inputs from SW17-0 and KEY3-0, outputs on HEX7-0, LEDR17-0 and LEDG8-0.
- Pin assignments: `src/quartus/*.qsf` (one revision per experiment); timing constraints: `src/quartus/*.sdc`.

## 3. Design methodology

The code pack is complete (src/, steps/, tb/, prog/, fpga/), but its board files are for the DE10-Lite and the Basys 3 only. The work was therefore: running every simulation and comparing it with the reference logs and the tables of the manual, answering every home exercise and check question, doing every 'change the code and run again' exercise on a copy (src/, steps/ and tb/ are never edited), the three Lab 12 exercises, and porting Lab 13 (and the board parts of Labs 1-4) to the DE2-115 with my own top levels, testbenches and Quartus project. I did not use any solution files.
Figure I.1 - The five stages and the lab exercise that adds each part (own drawing)

Flow used for every experiment: write the module in HDL -> self-checking testbench in simulation -> waveform check in GTKWave -> compile the board top level in Quartus -> program the DE2-115 over USB-Blaster (JTAG) -> fill the board test table and take photos.

## 4. Source code description

| File | Description |
|---|---|
| `src/adder.v` | adder: 32-bit adder (PC + 4 and branch target) |
| `src/alu.v` | alu: 32-bit ALU (Harris & Harris, Table 5.1) |
| `src/aludec.v` | aludec: ALU decoder (Harris & Harris, Table 7.2) |
| `src/controller.v` | controller: pipelined control unit |
| `src/datapath.v` | datapath: pipelined MIPS datapath (Harris & Harris, Fig. 7.58, with j and addi) |
| `src/dmem.v` | dmem: data memory (64 words, combinational read, synchronous write) |
| `src/eqcmp.v` | eqcmp: equality comparator used for the branch decision in Decode |
| `src/flopenr.v` | flopenr: register with asynchronous reset and ENABLE (PC: en = ~StallF) |
| `src/flopenrc.v` | flopenrc: register with asynchronous reset, enable and synchronous clear |
| `src/flopr.v` | flopr: register with asynchronous reset (pipeline registers M/W, PC without stall) |
| `src/floprc.v` | floprc: register with asynchronous reset and synchronous CLEAR |
| `src/hazard.v` | hazard: hazard unit (Harris & Harris, Section 7.5.3, Fig. 7.58) |
| `src/imem.v` | imem: instruction memory (64 words, combinational read) |
| `src/maindec.v` | maindec: main decoder (Harris & Harris, Table 7.5) |
| `src/mips.v` | mips: pipelined MIPS processor = controller + datapath + hazard unit |
| `src/mux2.v` | mux2: 2-to-1 multiplexer |
| `src/mux3.v` | mux3: 3-to-1 multiplexer (ForwardAE, ForwardBE) |
| `src/regfile.v` | regfile: 32 x 32 register file, $0 = 0 |
| `src/signext.v` | signext: sign extension of a 16-bit immediate |
| `src/sl2.v` | sl2: shift left by 2 (multiply by 4) |
| `src/top.v` | top: pipelined MIPS processor with instruction and data memories |
| `src/ext_bne/controller.v` | controller (ext_bne, Lab 12 exercise 3: PCSrcD for beq and bne): pipelined control unit |
| `src/ext_bne/maindec.v` | maindec (ext_bne, Lab 12 exercise 3: + bne, op 000101): main decoder (Harris & Harris, Table 7.5) |
| `src/fpga/cpu_board.v` | cpu_board: board-independent part of Lab 13 - the pipelined MIPS on an FPGA kit |
| `src/fpga/datapath_dbg.v` | datapath_dbg: the Lab 11 datapath with debug outputs for the FPGA board |
| `src/fpga/debounce.v` | debounce: synchronise a push button and accept a new level only when it has |
| `src/fpga/dmem_dbg.v` | dmem_dbg: data memory with a debug read port (word address) for the FPGA display |
| `src/fpga/hex7seg.v` | hex7seg: hexadecimal digit -> seven segments, ACTIVE LOW (0 = segment on) |
| `src/fpga/lab_demos.v` | lab_demos: board-independent FPGA exercises of Labs 0-4 (pipelined MIPS lab manual) |
| `src/fpga/mips_dbg.v` | mips_dbg: the Lab 11 processor with debug outputs for the FPGA board |
| `src/fpga/regfile_dbg.v` | regfile_dbg: register file with a third (debug) read port for the FPGA display |
| `src/fpga/top_basys3.v` | top_basys3: Lab 13 top level for the Digilent Basys 3 (Artix-7, 100 MHz) |
| `src/fpga/top_basys3_lab.v` | top_basys3_lab: Labs 0-4 on the Basys 3 - set LAB below |
| `src/fpga/top_de10lite.v` | top_de10lite: Lab 13 top level for the Terasic DE10-Lite (MAX 10, 50 MHz) |
| `src/fpga/top_de10lite_lab.v` | top_de10lite_lab: Labs 0-4 on the DE10-Lite - set LAB below |
| `src/fpga/top_de2_115.v` | top_de2_115: Lab 13 top level for the Terasic DE2-115 (Cyclone IV E EP4CE115F29C7, 50 MHz) |
| `src/fpga/top_de2_115_lab.v` | top_de2_115_lab: Labs 0-4 on the DE2-115 - set LAB with the Quartus parameter (set_parameter -name LAB n) |
| `src/steps/lab05_fetch/fetch.v` | fetch: Lab 5 - the Fetch stage of the pipelined MIPS processor |
| `src/steps/lab06_decode/decode.v` | decode: Lab 6 - Fetch and Decode stages |
| `src/steps/lab07_execute/execute.v` | execute: Lab 7 - Fetch, Decode and Execute stages |
| `src/steps/lab08_memwb/datapath.v` | datapath: Lab 8 - complete five-stage datapath WITHOUT hazard handling |
| `src/steps/lab08_memwb/mips.v` | mips: Lab 8 - controller + datapath, no hazard unit |
| `src/steps/lab09_forward/datapath.v` | datapath: Lab 9 - Lab 8 datapath + forwarding multiplexers in the Execute stage |
| `src/steps/lab09_forward/hazard.v` | hazard: Lab 9 - hazard unit, part 1: forwarding to the Execute stage only |
| `src/steps/lab09_forward/mips.v` | mips: Lab 9 - controller + datapath + hazard unit (forwarding only) |
| `src/steps/lab10_stall/datapath.v` | datapath: Lab 10 - Lab 9 datapath + stall support |
| `src/steps/lab10_stall/hazard.v` | hazard: Lab 10 - hazard unit, part 2: forwarding + load-use stall |
| `src/steps/lab10_stall/mips.v` | mips: Lab 10 - controller + datapath + hazard unit (forwarding and load-use stall) |

Testbenches (`testbench/`): `tb_alu.v`, `tb_board_prog.v`, `tb_controller.v`, `tb_cpu_board.v`, `tb_decoders.v`, `tb_flops.v`, `tb_hazard.v`, `tb_lab.v`, `tb_lab05_fetch.v`, `tb_lab06_decode.v`, `tb_lab07_execute.v`, `tb_lab_tables.v`, `tb_misc.v`, `tb_mux.v`, `tb_regfile.v`, `tb_top.v`, `tb_top_de2_115.v`, `testbench.v`

## 5. Simulation procedure

The scripts are kept exactly as used in the lab project, where the folders are named `rtl/` (or `src/`), `tb/` and `sim/`. In this repository: design files -> `src/`, testbenches and run scripts -> `testbench/`, simulation outputs -> `simulation/`.

```sh
./run_lab.sh all                        # all testbenches of Lab Exercises 1-13
sh lab12_faults.sh                      # fault-injection campaign (Lab Exercise 12)
```

## 6. Simulation results

PASS lines collected from the simulation logs in `simulation/` (full logs and VCD files are in that folder; waveform screenshots are in `evidence/`).

```
PASS tb_flops
PASS tb_mux
PASS tb_misc
PASS tb_alu
PASS tb_regfile
PASS tb_decoders
PASS tb_controller
PASS tb_lab05_fetch
PASS tb_lab06_decode
PASS tb_lab07_execute
PASS sim/nohazard : 13 writes/stores checked
PASS sim/forward : 13 writes/stores checked
PASS sim/loaduse : 18 writes/stores checked
PASS tb_hazard
PASS sim/mipstest : 13 writes/stores checked
PASS sim/t1_forward : 14 writes/stores checked
PASS sim/t2_lwstall : 18 writes/stores checked
PASS sim/t3_branch : 19 writes/stores checked
PASS sim/t4_program : 52 writes/stores checked
PASS tb_cpu_board
board run: 4 registers checked, 0 errors -> PASS
board run: 5 registers checked, 0 errors -> PASS
board run: 9 registers checked, 0 errors -> PASS
lab tables: 28 rows, 0 errors -> PASS
top_de2_115: 0 errors -> PASS
tb_board_mipstest: board run: 5 registers checked, 0 errors -> PASS
tb_board_t4: board run: 9 registers checked, 0 errors -> PASS
tb_board_bne: board run: 4 registers checked, 0 errors -> PASS
ex10_loaduse_orig: PASS sim/experiments/loaduse : 18 writes/stores checked  0 error lines
ex10_loaduse_reorder: PASS sim/experiments/loaduse_reorder : 18 writes/stores checked  0 error lines
ex11_myprog: PASS sim/experiments/myprog : 27 writes/stores checked  0 error lines
ex12_t5_f2f5: PASS sim/experiments/t5_f2f5 : 10 writes/stores checked  0 error lines
ex12_bne_test: PASS sim/experiments/bne_test : 16 writes/stores checked  0 error lines
ex12_bne_reg_mipstest: PASS sim/mipstest : 13 writes/stores checked  0 error lines
ex12_bne_reg_forward: PASS sim/forward : 13 writes/stores checked  0 error lines
ex12_bne_reg_loaduse: PASS sim/loaduse : 18 writes/stores checked  0 error lines
ex12_bne_reg_t1_forward: PASS sim/t1_forward : 14 writes/stores checked  0 error lines
ex12_bne_reg_t2_lwstall: PASS sim/t2_lwstall : 18 writes/stores checked  0 error lines
ex12_bne_reg_t3_branch: PASS sim/t3_branch : 19 writes/stores checked  0 error lines
ex12_bne_reg_t4_program: PASS sim/t4_program : 52 writes/stores checked  0 error lines
```

## 7. Hardware implementation results

Quartus compilation summary (from the report):

| Revision | Top / parameter | LEs | Registers | Mem. bits | Pins | Fmax (Slow 85C) | Err / crit / warn |
|---|---|---|---|---|---|---|---|
| ex00_tools | lab, LAB 0 | 17 | 0 | 0 | 95 | - (no clock path) | 0 / 0 / 73 |
| ex01_flops | lab, LAB 1 | 82 | 52 | 0 | 95 | 326.05 MHz (CLOCK_50) | 0 / 0 / 80 |
| ex02_mux | lab, LAB 2 | 38 | 0 | 0 | 95 | - (no clock path) | 0 / 0 / 72 |
| ex03_alu | lab, LAB 3 | 29 | 0 | 0 | 95 | - (no clock path) | 0 / 0 / 79 |
| ex04_control | lab, LAB 4 | 28 | 0 | 0 | 95 | - (no clock path) | 0 / 0 / 79 |
| ex13_cpu | cpu, mipstest.hex | 4,565 | 2972 | 0 | 104 | 237.53 MHz (CLOCK_50) | 0 / 0 / 37 |
| ex13_t4 | cpu, t4_program.hex | 5,492 | 3494 | 0 | 104 | 237.14 MHz (CLOCK_50) | 0 / 0 / 37 |
| ex12_bne | cpu + bne, bne_test.hex | 4,573 | 2971 | 0 | 104 | 237.14 MHz (CLOCK_50) | 0 / 0 / 37 |
| gl_ram | cpu, DIV 4 DB 2 (check) | 4,521 | 2919 | 0 | 104 | 504.29 MHz (CLOCK_50) | 0 / 0 / 37 |

Quartus reports (fit/map/sta summaries, pin files): `evidence/quartus/` (`ex00_tools.fit.summary`, `ex00_tools.flow.rpt`, `ex00_tools.map.summary`, `ex00_tools.pin`, `ex00_tools.sta.summary`, `ex01_flops.fit.summary`, `ex01_flops.flow.rpt`, `ex01_flops.map.summary` ...)

Board photos and screenshots (`evidence/`):

<img src="evidence/E13_2_press7.jpg" width="260">
<img src="evidence/E13_3_press11.jpg" width="260">
<img src="evidence/E13_4_done.jpg" width="260">
<img src="evidence/E1_3_ex01.jpg" width="260">
<img src="evidence/E2_2_ex02.jpg" width="260">
<img src="evidence/E3_3_ex03.jpg" width="260">

All 34 evidence images: [evidence/](evidence/)

Block diagrams: [datapath_stages.png](evidence/diagrams/datapath_stages.png), [hierarchy.png](evidence/diagrams/hierarchy.png), [pipeline_mipstest.png](evidence/diagrams/pipeline_mipstest.png)

## 8. Problems encountered and solutions

For the DE2-115 I wrote the top levels, a pin-level testbench that decodes the seven-segment digits, a run-mode testbench and the Quartus project (8 board revisions, 0 errors). The most instructive result came from the gate-level simulation: the RTL was correct, yet the netlist failed because Quartus had moved the falling-edge register file into a RAM whose read is sampled at the rising edge. Turning off automatic RAM recognition fixed it, verified on the netlist.
Still to do on the board (by the student): the Observed columns, the photos in the evidence boxes, the cover fields and the TA checkpoints.

## 9. Conclusion

All 13 labs of the code pack run and reproduce the reference logs; every home-exercise table was filled in and agrees with the simulation; every code-change experiment produced the predicted failure. The complete processor runs mipstest in 25 cycles (17 instructions, 2 stalls, 2 flushes), all seven regression programs pass, the fault table F1-F9 is reproduced and extended (t5 detects F2 and F5, F10 is detected by three programs), and bne was added and verified with the whole regression.

## 10. Laboratory report

- [report/LAB7_DSD_VANTHAOMINH_EEEEIU22097.pdf](report/LAB7_DSD_VANTHAOMINH_EEEEIU22097.pdf)
