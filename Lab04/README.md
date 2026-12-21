# Lab 04 - Building Blocks of the Single-Cycle Microprocessor

**BASIC BUILDING BLOCKS OF THE SINGLE-CYCLE MICROPROCESSOR USING VERILOG ON THE DE2-115 FPGA KIT**

Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) | Language: Verilog | Tools: Quartus Prime Lite 20.1, Icarus Verilog / ModelSim, GTKWave

## 1. Objectives

Lab 4 builds every block of the single-cycle MIPS datapath (Lecture 9) as a separate Verilog module, proves it with a self-checking testbench and runs it on the DE2-115. Experiments 3, 5 and 10 connect tested blocks into the first pieces of the datapath: PC + 4, instruction fetch, and register file + ALU.
Every TODO of the student pack was completed (rtl/ and board/lab4_e3_top.v ... lab4_e10_top.v); the original files are kept in student_skeleton/. The coding rules were followed everywhere: ports connected by name, assign / always @(*) for combinational logic with every output assigned (no latch), <= in clocked blocks, one clock (CLOCK_50) and clock enables from key_pulse / tick_gen. Quartus: instead of changing the top-level entity by hand, the project has one revision per experiment with the same files and pins; NAP_KIT/nap_lab4_eN.bat programs a revision with one click. lab4_prog.dat is in the quartus/ folder for $readmemh.
The output is identical to the expected output in Section II.0 of the manual; Icarus reported no warning with -Wall. Two testbenches were added: tb_board_tables.v runs every row of the ten board test tables of the manual on the board top levels (98 checks, HEX segments decoded back to digits) and tb_zeroext.v tests the zero extension of question 6.3. While writing tb_board_tables the run-mode row of Table 6 first failed by one step; the cause was a race in the testbench (SW17 was set in the same time step as the clock edge that produced a tick), fixed by changing the switch at the falling edge - the design was correct.
- 1. Widths. PC 32 bits, instruction 32 bits, register number 5 bits, immediate 16 bits, register 32 bits. A register number is 5 bits because MIPS has 32 = 2^5 registers.
2. PC = 0x0000001C. Byte address 28 / 4 = word 7 (sub $s2, $t0, $t1). The word is selected by PC[7:2] = 000111 (6 bits for 64 words). Bits [1:0] are always 00 because every instruction is 4 bytes and word-aligned, so they carry no information.
- 3. Sign extension. 0x8004 -> 0xFFFF8004 (negative, sign bit 1), shifted left by 2 -> 0xFFFE0010. 0x7FF0 -> 0x00007FF0, shifted -> 0x0001FFC0.

## 2. Design specifications

Experiments carried out in this lab:

1. The program counter register
2. The 32-bit adder
3. The datapath PC = PC + 4
4. The instruction memory
5. The instruction fetch datapath
6. Multiplexer, sign extension and shift left 2
7. The register file
8. The ALU
9. The data memory
10. Register file + ALU - executing R-type instructions

- Target: DE2-115, 50 MHz clock (CLOCK_50); inputs from SW17-0 and KEY3-0, outputs on HEX7-0, LEDR17-0 and LEDG8-0.
- Pin assignments: `src/quartus/*.qsf` (one revision per experiment); timing constraints: `src/quartus/*.sdc`.

## 3. Design methodology

Every TODO of the student pack was completed (rtl/ and board/lab4_e3_top.v ... lab4_e10_top.v); the original files are kept in student_skeleton/. The coding rules were followed everywhere: ports connected by name, assign / always @(*) for combinational logic with every output assigned (no latch), <= in clocked blocks, one clock (CLOCK_50) and clock enables from key_pulse / tick_gen. Quartus: instead of changing the top-level entity by hand, the project has one revision per experiment with the same files and pins; NAP_KIT/nap_lab4_eN.bat programs a revision with one click. lab4_prog.dat is in the quartus/ folder for $readmemh.
The output is identical to the expected output in Section II.0 of the manual; Icarus reported no warning with -Wall. Two testbenches were added: tb_board_tables.v runs every row of the ten board test tables of the manual on the board top levels (98 checks, HEX segments decoded back to digits) and tb_zeroext.v tests the zero extension of question 6.3. While writing tb_board_tables the run-mode row of Table 6 first failed by one step; the cause was a race in the testbench (SW17 was set in the same time step as the clock edge that produced a tick), fixed by changing the switch at the falling edge - the design was correct.

Flow used for every experiment: write the module in HDL -> self-checking testbench in simulation -> waveform check in GTKWave -> compile the board top level in Quartus -> program the DE2-115 over USB-Blaster (JTAG) -> fill the board test table and take photos.

## 4. Source code description

| File | Description |
|---|---|
| `src/adder.v` | adder: 32-bit adder without carry (PC + 4, branch target) |
| `src/alu.v` | alu: 32-bit ALU of the single-cycle MIPS |
| `src/dmem.v` | dmem: data memory, 64 words; read is combinational, write on the clock edge |
| `src/fetch.v` | fetch: Experiment 5 - the instruction-fetch datapath |
| `src/flopenr.v` | flopenr: WIDTH-bit register with asynchronous reset and clock ENABLE (the PC) |
| `src/flopr.v` | flopr: WIDTH-bit register with asynchronous reset (the PC of the lecture) |
| `src/imem.v` | imem: instruction memory (ROM), 64 words, loaded from a hex file |
| `src/mux2.v` | mux2: 2-to-1 multiplexer, WIDTH bits |
| `src/pc_inc.v` | pc_inc: Experiment 3 - the datapath PC = PC + 4 |
| `src/regfile.v` | regfile: 32 x 32-bit register file, 2 read ports, 1 write port |
| `src/rtype_dp.v` | rtype_dp: Experiment 10 - register file + ALU = the R-type part of the datapath |
| `src/signext.v` | signext: 16-bit immediate -> 32 bits, copies the sign bit a[15] |
| `src/sl2.v` | sl2: shift left by 2 (multiply by 4) - word offset -> byte offset |
| `src/board/lab4_board.v` | DSD Lab 4 - board helper modules (the same modules as in Labs 2 - 3) |
| `src/board/lab4_e10_top.v` | lab4_e10_top: Experiment 10 - register file + ALU: executing R-type operations by hand |
| `src/board/lab4_e1_top.v` | lab4_e1_top: Experiment 1 - the PC register (flopenr) on the DE2-115 |
| `src/board/lab4_e2_top.v` | lab4_e2_top: Experiment 2 - the 32-bit adder on the DE2-115 |
| `src/board/lab4_e3_top.v` | lab4_e3_top: Experiment 3 - PC = PC + 4 |
| `src/board/lab4_e4_top.v` | lab4_e4_top: Experiment 4 - the instruction memory (64 words, loaded from lab4_prog.dat) |
| `src/board/lab4_e5_top.v` | lab4_e5_top: Experiment 5 - instruction fetch: PC -> instruction memory -> instruction |
| `src/board/lab4_e6_top.v` | lab4_e6_top: Experiment 6 - sign extension, shift left 2 and the 2:1 multiplexer |
| `src/board/lab4_e7_top.v` | lab4_e7_top: Experiment 7 - the register file (32 x 32 bits) |
| `src/board/lab4_e8_top.v` | lab4_e8_top: Experiment 8 - the ALU |
| `src/board/lab4_e9_top.v` | lab4_e9_top: Experiment 9 - the data memory (64 words) |
| `src/extra/adder_cla.v` | adder (carry-lookahead version): eight 4-bit CLA blocks with a ripple between the blocks |
| `src/extra/dmem_sync.v` | dmem_sync: data memory with a SYNCHRONOUS (clocked) read - additional exercise 3 |
| `src/extra/tb_dmem_sync.v` | tb_dmem_sync: synchronous-read data memory - the data appears one clock after the address |
| `src/extra/tb_zeroext.v` | tb_zeroext: zero vs sign extension, and andi $s2, $s1, imm with both (self-checking) |
| `src/extra/zeroext.v` | zeroext: 16-bit immediate -> 32 bits with ZEROS in the upper half (andi, ori, xori) |

Testbenches (`testbench/`): `tb_adder.v`, `tb_alu.v`, `tb_board_tables.v`, `tb_boards.v`, `tb_dmem.v`, `tb_fetch.v`, `tb_flopenr.v`, `tb_imem.v`, `tb_mux2.v`, `tb_pc_inc.v`, `tb_regfile.v`, `tb_rtype_dp.v`, `tb_signext.v`

## 5. Simulation procedure

The scripts are kept exactly as used in the lab project, where the folders are named `rtl/` (or `src/`), `tb/` and `sim/`. In this repository: design files -> `src/`, testbenches and run scripts -> `testbench/`, simulation outputs -> `simulation/`.

```sh
sh sim/run_all.sh                       # every testbench of the ten experiments + board-table testbench
```

## 6. Simulation results

PASS lines collected from the simulation logs in `simulation/` (full logs and VCD files are in that folder; waveform screenshots are in `evidence/`).

```
adder: 1004 tests, 0 errors -> PASS
alu: 16 vectors, 0 errors -> PASS
board tables: 0 errors -> PASS
boards: 0 errors -> PASS
dmem: 0 errors -> PASS
fetch: 0 errors -> PASS
flopr/flopenr: 0 errors -> PASS
imem: 0 errors -> PASS
mux2: 512 tests, 0 errors -> PASS
pc_inc: final pc = 00000060, 0 errors -> PASS
regfile: 0 errors -> PASS
rtype_dp: 0 errors -> PASS
signext/sl2: 0 errors -> PASS
zeroext/andi: 0 errors -> PASS
```

## 7. Hardware implementation results

Quartus compilation summary (from the report):

| Revision | Logic elements | Registers | Memory bits | Pins | Fmax (Slow 1200mV 85C) |
|---|---|---|---|---|---|
| lab4_e1 | 38 | 21 | 0 | 106 | 284.33 MHz |
| lab4_e2 | 59 | 0 | 0 | 106 | no clock path (combinational) |
| lab4_e3 | 115 | 45 | 0 | 106 | 166.83 MHz |
| lab4_e4 | 106 | 0 | 0 | 106 | no clock path (combinational) |
| lab4_e5 | 214 | 60 | 0 | 106 | 215.1 MHz |
| lab4_e6 | 49 | 0 | 0 | 106 | no clock path (combinational) |
| lab4_e7 | 433 | 259 | 0 | 106 | 165.23 MHz |
| lab4_e8 | 81 | 0 | 0 | 106 | no clock path (combinational) |
| lab4_e9 | 687 | 515 | 0 | 106 | 179.53 MHz |
| lab4_e10 | 2,136 | 1030 | 0 | 106 | 67.87 MHz |

Compilation results per revision:

- Quartus (lab4_e1, top lab4_e1_top): 38 logic elements, 21 registers, 0 memory bits, 106 pins, Fmax (Slow 1200 mV 85 C) = 284.33 MHz; 0 errors, 0 critical warnings.
- Quartus (lab4_e2, top lab4_e2_top): 59 logic elements, 0 registers, 0 memory bits, 106 pins, Fmax (Slow 1200 mV 85 C) = no clock path (combinational); 0 errors, 0 critical warnings.
- Quartus (lab4_e3, top lab4_e3_top): 115 logic elements, 45 registers, 0 memory bits, 106 pins, Fmax (Slow 1200 mV 85 C) = 166.83 MHz; 0 errors, 0 critical warnings.
- Quartus (lab4_e5, top lab4_e5_top): 214 logic elements, 60 registers, 0 memory bits, 106 pins, Fmax (Slow 1200 mV 85 C) = 215.1 MHz; 0 errors, 0 critical warnings.
- Quartus (lab4_e6, top lab4_e6_top): 49 logic elements, 0 registers, 0 memory bits, 106 pins, Fmax (Slow 1200 mV 85 C) = no clock path (combinational); 0 errors, 0 critical warnings.
- Quartus (lab4_e7, top lab4_e7_top): 433 logic elements, 259 registers, 0 memory bits, 106 pins, Fmax (Slow 1200 mV 85 C) = 165.23 MHz; 0 errors, 0 critical warnings.
- Quartus (lab4_e8, top lab4_e8_top): 81 logic elements, 0 registers, 0 memory bits, 106 pins, Fmax (Slow 1200 mV 85 C) = no clock path (combinational); 0 errors, 0 critical warnings. (ALU alone with 32-bit operands: 143 LEs.)
- Quartus (lab4_e9, top lab4_e9_top): 687 logic elements, 515 registers, 0 memory bits, 106 pins, Fmax (Slow 1200 mV 85 C) = 179.53 MHz; 0 errors, 0 critical warnings.
- Quartus (lab4_e10, top lab4_e10_top): 2,136 logic elements, 1030 registers, 0 memory bits, 106 pins, Fmax (Slow 1200 mV 85 C) = 67.87 MHz; 0 errors, 0 critical warnings.

Quartus reports (fit/map/sta summaries, pin files): `evidence/quartus/` (`lab4_e1.fit.summary`, `lab4_e1.flow.rpt`, `lab4_e1.map.summary`, `lab4_e1.pin`, `lab4_e1.sta.summary`, `lab4_e10.fit.summary`, `lab4_e10.flow.rpt`, `lab4_e10.map.summary` ...)

Board photos and screenshots (`evidence/`):

<img src="evidence/E10_sub.jpg" width="260">
<img src="evidence/E1_step5.jpg" width="260">
<img src="evidence/E1_step6_hold.jpg" width="260">
<img src="evidence/E2_m128m1_lo.jpg" width="260">
<img src="evidence/E3_0010.jpg" width="260">
<img src="evidence/E4_andi.jpg" width="260">

All 11 evidence images: [evidence/](evidence/)

Block diagrams: [blk_e10_rtype_dp.png](evidence/diagrams/blk_e10_rtype_dp.png), [blk_e3_pc_inc.png](evidence/diagrams/blk_e3_pc_inc.png), [blk_e5_fetch.png](evidence/diagrams/blk_e5_fetch.png), [gate_flopenr_bit.png](evidence/diagrams/gate_flopenr_bit.png), [gate_mux2_bit.png](evidence/diagrams/gate_mux2_bit.png)

## 8. Problems encountered and solutions

Most difficult block: the register file and the memories, not because of the Verilog (a few lines) but because of what Quartus makes of them: with asynchronous reads they cannot use M9K blocks, so a 32 x 32 register file costs 1024 flip-flops and about 1600 LEs, and the 64-word data memory alone 2048 flip-flops - the synchronous-read version fits in one M9K. Most interesting bug found by a testbench: in my own tb_board_tables the run-mode row of Table 6 was one step short; it was not the design but a race in the testbench (the switch changed in the same time step as the clock edge that produced a tick) - the same lesson as Q3.2: change and check signals away from the active clock edge. The bonus measurement was also instructive: a carry-lookahead adder is slower than '+' on an FPGA with a carry chain.

## 9. Conclusion

All ten building blocks were completed, every testbench of the lab passes (the output of run_all.sh matches the manual line by line), every row of the ten board test tables was reproduced in simulation on the real board top levels, and all ten experiments compile for the DE2-115. The fetch half (PC, adder, instruction memory) and the execute half (register file, ALU, data memory) of the single-cycle MIPS are ready; Lab 8 only has to add the control unit and the multiplexers and wire them together.

## 10. Laboratory report

- [report/LAB4_DSD_VANTHAOMINH_EEEEIU22097.pdf](report/LAB4_DSD_VANTHAOMINH_EEEEIU22097.pdf)
