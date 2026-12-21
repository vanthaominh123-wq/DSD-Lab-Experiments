# Lab 08 - Pipelined RISC-V Processor

**DESIGN OF A PIPELINED RISC-V PROCESSOR ON AN FPGA KIT (DE2-115)**

Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) | Language: Verilog | Tools: Quartus Prime Lite 20.1, Icarus Verilog / ModelSim, GTKWave

## 1. Objectives

Lab 8 builds the five-stage pipelined RISC-V processor of Lecture 13 (Harris & Harris, RISC-V edition, 7.5) in three parts: the building blocks with their own testbenches (Lab Exercises 0-6), the pipeline assembled in nine steps, each adding one block and checked cycle by cycle (7-15), and verification, FPGA implementation and the bne/jalr extension (16-18).
The code pack is complete, but its board files are for the DE10-Lite and the Basys 3, and the RISC-V assembler it calls (riscv64-unknown-elf-as) is not installed on this PC. The work was therefore: running every simulation and comparing it with the reference logs of the code pack, filling in every home-exercise table from my own reasoning and checking it against the simulation, answering every check question, doing every 'change the code and run again' exercise on a copy (src/, steps/, tb/ and tests/ are never edited), writing an assembler, and porting Labs 0-5, 17 and 18 to the DE2-115 with my own top levels, testbenches and Quartus project. I did not use any solution files.
- Figure I.1 - Part B: the nine steps and the lab exercise of each (own drawing)
- Figure I.2 - Hierarchy of the two DE2-115 top levels
sh run_all.sh runs every testbench of the manual. My output (sim/run_all.out, logs copied to sim/logs/) was compared line by line with the reference logs in logs/: identical, except that the newer Icarus prints 'WARNING ... $readmemh: Not enough words' for program files shorter than the 64-word memory (filtered in this report).
- Own testbenches, lint, experiments and figures (sim/run_extra.sh; the experiment part is shown in each lab):

## 2. Design specifications

Experiments carried out in this lab:

1. Lab Exercise 0 - Tools, the RISC-V Subset and the FPGA Kit
2. Lab Exercise 1 - Pipeline Registers
3. Lab Exercise 2 - Multiplexers, Adder and Extend Unit
4. Lab Exercise 3 - The ALU
5. Lab Exercise 4 - Register File and Memories
6. Lab Exercise 5 - The Pipelined Control Unit
7. Lab Exercise 6 - The Hazard Unit
8. The Fetch Stage
9. Decode Register and Register File
10. Control Decoders and Extend Unit
11. The Execute Stage
12. The Memory Stage
13. The Writeback Stage (Datapath without Hazard Unit)
14. Forwarding
15. The Load-Use Stall
16. Branches and Jumps - the Complete Processor
17. Lab Exercise 16 - Verification of the Complete Processor
18. Lab Exercise 17 - The Pipelined Processor on the FPGA Kit
19. bne and jalr

- Target: DE2-115, 50 MHz clock (CLOCK_50); inputs from SW17-0 and KEY3-0, outputs on HEX7-0, LEDR17-0 and LEDG8-0.
- Pin assignments: `src/quartus/*.qsf` (one revision per experiment); timing constraints: `src/quartus/*.sdc`.

## 3. Design methodology

The code pack is complete, but its board files are for the DE10-Lite and the Basys 3, and the RISC-V assembler it calls (riscv64-unknown-elf-as) is not installed on this PC. The work was therefore: running every simulation and comparing it with the reference logs of the code pack, filling in every home-exercise table from my own reasoning and checking it against the simulation, answering every check question, doing every 'change the code and run again' exercise on a copy (src/, steps/, tb/ and tests/ are never edited), writing an assembler, and porting Labs 0-5, 17 and 18 to the DE2-115 with my own top levels, testbenches and Quartus project. I did not use any solution files.
Figure I.1 - Part B: the nine steps and the lab exercise of each (own drawing)

Flow used for every experiment: write the module in HDL -> self-checking testbench in simulation -> waveform check in GTKWave -> compile the board top level in Quartus -> program the DE2-115 over USB-Blaster (JTAG) -> fill the board test table and take photos.

## 4. Source code description

| File | Description |
|---|---|
| `src/adder.v` | adder: 32-bit adder (PC + 4 and branch / jump target PC + ImmExt) |
| `src/alu.v` | alu: 32-bit ALU of the RISC-V processor (Harris & Harris) |
| `src/aludec.v` | aludec: ALU Decoder (Harris & Harris Table 7.3) |
| `src/controller.v` | controller: pipelined control unit (Harris & Harris Fig. 7.58) |
| `src/datapath.v` | datapath: 5-stage pipelined RISC-V datapath (Harris & Harris Fig. 7.61) |
| `src/dmem.v` | dmem: data memory (RAM, 64 words): combinational read, write at the rising clock edge |
| `src/extend.v` | extend: build the 32-bit immediate from the instruction fields |
| `src/flopenr.v` | flopenr: register with asynchronous reset and ENABLE (PC: en = ~StallF) |
| `src/flopenrc.v` | flopenrc: register with asynchronous reset, ENABLE and synchronous CLEAR |
| `src/flopr.v` | flopr: register with asynchronous reset (pipeline registers M/W, PC without stall) |
| `src/floprc.v` | floprc: register with asynchronous reset and synchronous CLEAR |
| `src/hazard.v` | hazard: Hazard Unit (Harris & Harris Section 7.5.3) |
| `src/imem.v` | imem: instruction memory (ROM, 64 words, combinational read) |
| `src/maindec.v` | maindec: Main Decoder (Harris & Harris Table 7.6) - purely combinational |
| `src/mux2.v` | mux2: 2-to-1 multiplexer |
| `src/mux3.v` | mux3: 3-to-1 multiplexer (ResultSrc, ForwardAE, ForwardBE) |
| `src/regfile.v` | regfile: 32 x 32 register file, x0 = 0 |
| `src/riscv.v` | riscv: 5-stage pipelined RISC-V processor = controller + datapath + hazard unit |
| `src/top.v` | top: pipelined RISC-V processor + instruction memory + data memory |
| `src/ext/controller.v` | controller: pipelined control unit, EXTENDED with bne and jalr (Lab Exercise 18) |
| `src/ext/datapath.v` | datapath: 5-stage pipelined RISC-V datapath, EXTENDED with jalr (Lab Exercise 18) |
| `src/ext/maindec.v` | maindec: Main Decoder (Harris & Harris Table 7.6) - purely combinational |
| `src/ext/riscv.v` | riscv: 5-stage pipelined RISC-V processor, EXTENDED with bne and jalr (Lab Exercise 18) |
| `src/fpga/cpu_board.v` | cpu_board: board-independent part of Lab Exercise 17 - the pipelined RISC-V on an FPGA kit |
| `src/fpga/datapath_dbg.v` | datapath_dbg: src/datapath.v with debug outputs for the FPGA kit (Lab Exercise 17) |
| `src/fpga/debounce.v` | debounce: synchroniser + debouncer for a mechanical push button |
| `src/fpga/dmem_dbg.v` | dmem_dbg: the data memory with a second read port (a2 -> rd2) for the display |
| `src/fpga/hex7seg.v` | hex7seg: hexadecimal digit -> seven-segment pattern, segments {g,f,e,d,c,b,a}, ACTIVE LOW |
| `src/fpga/imem_rom.v` | imem_rom: instruction memory for synthesis (64-word ROM, combinational read) |
| `src/fpga/lab_demos.v` | lab_demos.v - small board designs for Lab Exercises 0, 1, 2, 3 and 5 |
| `src/fpga/regfile_dbg.v` | regfile_dbg: the register file of the lecture with a THIRD read port (a4 -> rd4) for the display |
| `src/fpga/riscv_dbg.v` | riscv_dbg: src/riscv.v with debug outputs for the FPGA kit (Lab Exercise 17) |
| `src/fpga/top_basys3.v` | top_basys3: Digilent Basys 3 (Artix-7 XC7A35T, 100 MHz) top level of the DSD pipelined RISC-V labs |
| `src/fpga/top_de10lite.v` | top_de10lite: Terasic DE10-Lite (MAX 10 10M50DAF484C7G, 50 MHz) top level of the DSD pipelined RISC-V labs |
| `src/fpga/top_de2_115.v` | top_de2_115: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7, 50 MHz) top level of Lab Exercise 17 |
| `src/fpga/top_de2_115_lab.v` | top_de2_115_lab: DE2-115 top level of the demos of Lab Exercises 0, 1, 2, 3 and 5 (fpga/lab_demos.v) |
| `src/fpga_ext/datapath_dbg.v` | datapath_dbg (EXTENDED): fpga/datapath_dbg.v with the jalr changes of ext/datapath.v (Lab 18 on the kit; |
| `src/fpga_ext/riscv_dbg.v` | riscv_dbg (EXTENDED with bne and jalr): fpga/riscv_dbg.v with the changes of ext/riscv.v (own file, Lab 8 repo |
| `src/steps/forward.v` | forward: STEP 7 (Lab Exercise 13) - the forwarding part of the hazard unit |
| `src/steps/hazard_ls.v` | hazard_ls: STEP 8 (Lab Exercise 14) - forwarding + load-use stall |
| `src/steps/step1_fetch.v` | step1_fetch: STEP 1 of the assembly of the pipelined processor (Lab Exercise 7) |
| `src/steps/step2_decode.v` | step2_decode: STEP 2 (Lab Exercise 8) = step 1 + Decode pipeline register + register file |
| `src/steps/step3_decode_ctrl.v` | step3_decode_ctrl: STEP 3 (Lab Exercise 9) = step 2 + extend unit + control decoders |
| `src/steps/step4_execute.v` | step4_execute: STEP 4 (Lab Exercise 10) = step 3 + Execute stage |
| `src/steps/step5_memory.v` | step5_memory: STEP 5 (Lab Exercise 11) = step 4 + Memory stage |
| `src/steps/step6_writeback.v` | datapath6: STEP 6 (Lab Exercise 12) = step 5 + Writeback stage = the complete datapath WITHOUT hazard handling |
| `src/steps/step7_forward.v` | riscv7: STEP 7 = step 6 + forwarding |
| `src/steps/step8_stall.v` | riscv8: STEP 8 = step 7 + load-use stall |

Testbenches (`testbench/`): `tb_alu.v`, `tb_board.v`, `tb_board_prog.v`, `tb_controller.v`, `tb_decoders.v`, `tb_demos.v`, `tb_extend.v`, `tb_flops.v`, `tb_hazard.v`, `tb_lab_tables.v`, `tb_mem.v`, `tb_mux.v`, `tb_regfile.v`, `tb_step1.v`, `tb_step2.v`, `tb_step3.v`, `tb_step4.v`, `tb_step5.v`, `tb_top.v`, `tb_top_de2_115.v`, `testbench.v`

## 5. Simulation procedure

The scripts are kept exactly as used in the lab project, where the folders are named `rtl/` (or `src/`), `tb/` and `sim/`. In this repository: design files -> `src/`, testbenches and run scripts -> `testbench/`, simulation outputs -> `simulation/`.

```sh
sh run_all.sh                           # all testbenches (unit, steps 1-9, golden model, random programs, faults)
sh sim/run_extra.sh                     # extension bne / jalr
```

## 6. Simulation results

PASS lines collected from the simulation logs in `simulation/` (full logs and VCD files are in that folder; waveform screenshots are in `evidence/`).

```
PASS sim/ext_riscvtest : 16 events checked, last one in cycle 26
PASS sim/ext_t1_forward : 14 events checked, last one in cycle 18
PASS sim/ext_t2_lwstall : 19 events checked, last one in cycle 29
PASS sim/ext_t3_branch : 18 events checked, last one in cycle 50
PASS sim/ext_t4_bne : 25 events checked, last one in cycle 60
PASS sim/ext_t5_call : 33 events checked, last one in cycle 71
random: 200 PASS, 0 FAIL  | 11294 instructions, 13364 cycles, 206 stalls, 1064 flush bubbles, avg CPI 1.112
PASS sim/riscvtest : 16 events checked, last one in cycle 26
PASS tb_flops
PASS tb_mux
PASS tb_extend
PASS tb_alu
PASS tb_regfile
PASS tb_mem
PASS tb_decoders
PASS tb_controller
PASS tb_hazard
PASS tb_step1
PASS tb_step2
PASS tb_step3
PASS tb_step4
PASS tb_step5
riscvtest_nops   PASS     PASS     PASS     PASS
riscvtest_fwd    fail     PASS     PASS     PASS
t1_forward       fail     PASS     PASS     PASS
riscvtest_br     fail     fail     PASS     PASS
t2_lwstall       fail     fail     PASS     PASS
riscvtest        fail     fail     fail     PASS
t3_branch        fail     fail     fail     PASS
PASS sim/t1_forward : 14 events checked, last one in cycle 18
PASS sim/t2_lwstall : 19 events checked, last one in cycle 29
PASS sim/t3_branch : 18 events checked, last one in cycle 50
PASS tb_board
PASS tb_demos
=== summary: 26 PASS, 0 FAIL ===
PASS sim/riscvtest_nops : 16 events checked, last one in cycle 47
PASS sim/riscvtest_fwd : 16 events checked, last one in cycle 26
PASS sim/riscvtest_br : 16 events checked, last one in cycle 26
board run: 33 registers/words checked after 64 cycles (done LED = 0), 0 errors -> PASS
board run: 33 registers/words checked after 76 cycles (done LED = 0), 0 errors -> PASS
```

## 7. Hardware implementation results

Quartus compilation summary (from the report):

| Revision | Top / parameter | LEs | Registers | Mem. bits | Pins | Fmax CLOCK_50 (Slow 85C) | Err / crit / warn |
|---|---|---|---|---|---|---|---|
| ex00_tools | lab, LAB 0 | 17 | 0 | 0 | 106 | - (no clock path) | 0 / 0 / 71 |
| ex01_flops | lab, LAB 1 | 93 | 56 | 0 | 106 | 336.59 MHz (CLOCK_50) | 0 / 0 / 70 |
| ex02_extend | lab, LAB 2 | 49 | 0 | 0 | 106 | - (no clock path) | 0 / 0 / 77 |
| ex03_alu | lab, LAB 3 | 26 | 0 | 0 | 106 | - (no clock path) | 0 / 0 / 79 |
| ex05_control | lab, LAB 5 | 22 | 0 | 0 | 106 | - (no clock path) | 0 / 0 / 84 |
| ex17_cpu | cpu, riscvtest | 5,476 | 3580 | 90 | 106 | 307.69 MHz (CLOCK_50) | 0 / 0 / 35 |
| ex17_t3 | cpu, t3_branch | 5,732 | 3576 | 90 | 106 | 294.64 MHz (CLOCK_50) | 0 / 0 / 35 |
| ex18_ext | cpu + bne/jalr, t5_call | 5,644 | 3581 | 90 | 106 | 273.82 MHz (CLOCK_50) | 0 / 0 / 35 |
| gl_ram | cpu, DIV 3 DB 2 (check) | 5,404 | 3526 | 90 | 106 | 519.48 MHz (CLOCK_50) | 0 / 0 / 35 |
| gl_ram_auto | same, RAM recognition ON | 3,572 | 2539 | 4,186 | 106 | 529.38 MHz (CLOCK_50) | 0 / 0 / 40 |

Quartus reports (fit/map/sta summaries, pin files): `evidence/quartus/` (`ex00_tools.fit.summary`, `ex00_tools.flow.rpt`, `ex00_tools.map.summary`, `ex00_tools.pin`, `ex00_tools.sta.summary`, `ex01_flops.fit.summary`, `ex01_flops.flow.rpt`, `ex01_flops.map.summary` ...)

Board photos and screenshots (`evidence/`):

<img src="evidence/E0_2_ex00.jpg" width="260">
<img src="evidence/E17_2_press10.jpg" width="260">
<img src="evidence/E17_3_press17.jpg" width="260">
<img src="evidence/E17_4a_done.jpg" width="260">
<img src="evidence/E17_4b_mem100.jpg" width="260">
<img src="evidence/E1_2a_ex01_load.jpg" width="260">

All 41 evidence images: [evidence/](evidence/)

Block diagrams: [hierarchy.png](evidence/diagrams/hierarchy.png), [pipe_s6_nops.png](evidence/diagrams/pipe_s6_nops.png), [pipe_s8_t2.png](evidence/diagrams/pipe_s8_t2.png), [pipe_top_riscvtest.png](evidence/diagrams/pipe_top_riscvtest.png), [pipe_top_t3.png](evidence/diagrams/pipe_top_t3.png), [steps.png](evidence/diagrams/steps.png)

## 8. Problems encountered and solutions

Things I learned from my own experiments: a wrong priority in flopenrc survives every program because the processor never stalls and flushes Decode together; an 'improved' stall rule fails against the golden model until the model is changed too; M13 can be killed by a unit test once ZeroE is varied, and M16 only with a larger instruction memory. For the DE2-115 I wrote an assembler, the top levels, three board testbenches and the Quartus project, and checked the Quartus netlist by gate-level simulation.
Still to do on the board (by the student): the Observed columns, the photos in the evidence boxes, the cover fields and the TA checkpoints.

## 9. Conclusion

Every testbench of the code pack runs and reproduces the reference logs (26 PASS); every home-exercise table was filled in and agrees with the simulation; every code-change exercise produced the predicted failure. The complete processor runs riscvtest in 28 cycles (19 instructions, 1 stall, 2 taken branches, CPI 1.263), passes all programs, 200 random programs, and kills 18 of 18 mutants with unit and system tests together; the extension with bne and jalr passes all six programs.

## 10. Laboratory report

- [report/LAB8_DSD_EEEEIU22097_VANTHAOMINH.pdf](report/LAB8_DSD_EEEEIU22097_VANTHAOMINH.pdf)
