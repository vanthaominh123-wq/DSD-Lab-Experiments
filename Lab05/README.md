# Lab 05 - Single-Cycle MIPS Microprocessor

**SINGLE-CYCLE MIPS MICROPROCESSOR DESIGN USING VERILOG ON THE DE2-115 FPGA KIT**

Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) | Language: Verilog | Tools: Quartus Prime Lite 20.1, Icarus Verilog / ModelSim, GTKWave

## 1. Objectives

Lab 5 builds the single-cycle MIPS processor of Lecture 9 (DDCA 7.3) in Verilog: the building blocks, the controller and the datapath (in four steps), the complete processor verified cycle by cycle against a golden model, the processor on the DE2-115 with single-step and run modes, and an extension of the instruction set. The student pack (whose files still carry the old name lab8) was completed: every TODO in rtl/, board/lab8_top.v and exp6/; the original files are kept in student_skeleton/. All code follows the coding rules: ports connected by name, case statements with a default and every output assigned (no latch), <= only in clocked blocks, one clock CLOCK_50 with a clock enable.
- Figure I.1 - module hierarchy of the processor and the board top level
Quartus: one project lab5 with three revisions that share the pin assignments and board/lab8_top.v; lab5_exp6 and lab5_bonus use the files of exp6/ and extra/ instead of the changed rtl/ modules and set PROG1 with set_parameter. NAP_KIT/nap_<revision>.bat programs the board with one double-click. The .dat files are in quartus/.
Every line ends with PASS, Icarus reports no warning with -Wall, and the base-processor run with lab6_prog1 fails at cycle 7 (bne) exactly as Table 28 of the manual predicts. The last block are my own additions: tb_board_lab5.v runs the board test tables on lab8_top (keys pressed, HEX segments decoded back to digits), for the base, the Experiment 6 and the bonus processor, and the bonus processor is regression-tested with all nine programs.
- 1. Machine code.
- All four agree with Table 17 (memfile.lst). For beq the offset counts instructions after PC + 4: around is two instructions after the beq, i.e. one instruction after PC + 4, so imm = 1.

## 2. Design specifications

Experiments carried out in this lab:

1. Building blocks and unit testbenches
2. The controller
3. The datapath, built step by step
4. The complete processor
5. The processor on the DE2-115
6. Extending the instruction set - bne and ori
7. III.4 Performance (exercise 4)

- Target: DE2-115, 50 MHz clock (CLOCK_50); inputs from SW17-0 and KEY3-0, outputs on HEX7-0, LEDR17-0 and LEDG8-0.
- Pin assignments: `src/quartus/*.qsf` (one revision per experiment); timing constraints: `src/quartus/*.sdc`.

## 3. Design methodology

Figure I.1 - module hierarchy of the processor and the board top level
Quartus: one project lab5 with three revisions that share the pin assignments and board/lab8_top.v; lab5_exp6 and lab5_bonus use the files of exp6/ and extra/ instead of the changed rtl/ modules and set PROG1 with set_parameter. NAP_KIT/nap_<revision>.bat programs the board with one double-click. The .dat files are in quartus/.

Flow used for every experiment: write the module in HDL -> self-checking testbench in simulation -> waveform check in GTKWave -> compile the board top level in Quartus -> program the DE2-115 over USB-Blaster (JTAG) -> fill the board test table and take photos.

## 4. Source code description

| File | Description |
|---|---|
| `src/adder.v` | adder: 32-bit adder without carry (PC + 4, branch target) |
| `src/alu.v` | alu: 32-bit ALU of the single-cycle MIPS |
| `src/aludec.v` | aludec: ALU decoder - ALUOp from the main decoder + funct -> alucontrol |
| `src/controller.v` | controller: main decoder + ALU decoder + branch logic |
| `src/datapath.v` | datapath: PC logic, register file, ALU and the multiplexers |
| `src/dmem.v` | dmem: data memory, 64 words; read is combinational, write on the clock edge |
| `src/fetch.v` | fetch: Experiment 3, step A - the instruction-fetch unit alone |
| `src/flopenr.v` | flopenr: WIDTH-bit register with asynchronous reset and clock ENABLE (the PC) |
| `src/flopr.v` | flopr: WIDTH-bit register with asynchronous reset (the PC of the lecture) |
| `src/imem.v` | imem: instruction memory (ROM), 64 words, loaded from a hex file |
| `src/maindec.v` | maindec: main decoder - opcode -> control signals |
| `src/mips.v` | mips: single-cycle MIPS processor = controller + datapath |
| `src/mux2.v` | mux2: 2-to-1 multiplexer, WIDTH bits |
| `src/regfile.v` | regfile: 32 x 32-bit register file, 2 read ports, 1 write port |
| `src/signext.v` | signext: 16-bit immediate -> 32 bits, copies the sign bit a[15] |
| `src/sl2.v` | sl2: shift left by 2 (multiply by 4) - word offset -> byte offset |
| `src/top.v` | top: processor + instruction memory + data memory  (the unit we simulate) |
| `src/board/lab8_board.v` | DSD Lab 8 - board helper modules (the same modules as in Labs 2 - 4) |
| `src/board/lab8_top.v` | lab8_top: the single-cycle MIPS processor on the DE2-115 |
| `src/exp6/aludec.v` | aludec (Experiment 6): aluop = 11 now means OR (for ori) |
| `src/exp6/controller.v` | controller (Experiment 6): + bne and zeroext |
| `src/exp6/datapath.v` | datapath (Experiment 6): signext -> immext with zeroext; otherwise unchanged |
| `src/exp6/immext.v` | immext (Experiment 6): replaces signext |
| `src/exp6/maindec.v` | maindec (Experiment 6): main decoder extended with bne and ori |
| `src/exp6/mips.v` | mips (Experiment 6): + zeroext between controller and datapath |
| `src/extra/aludec.v` | aludec (bonus): 3-bit ALUOp - the main decoder can now ask for add, sub, or, and, slt directly |
| `src/extra/controller.v` | controller (bonus): + andi, slti, lui, jal, jr |
| `src/extra/datapath.v` | datapath (bonus): Experiment 6 datapath + lui, jal, jr |
| `src/extra/immext.v` | immext (bonus): sign / zero extension (Experiment 6) + lui |
| `src/extra/maindec.v` | maindec (bonus): Experiment 6 decoder + andi, slti, lui, jal     (Van Thao Minh, EEEEIU22097) |
| `src/extra/mips.v` | mips (bonus): controller + datapath with zeroext, lui, link, jr |

Testbenches (`testbench/`): `tb_adder.v`, `tb_alu.v`, `tb_aludec.v`, `tb_board_lab5.v`, `tb_controller.v`, `tb_controller_x.v`, `tb_fetch.v`, `tb_flopenr.v`, `tb_lab8_top.v`, `tb_maindec.v`, `tb_mem.v`, `tb_mux2.v`, `tb_regfile.v`, `tb_signext.v`, `tb_top.v`, `tb_top_manual.v`

## 5. Simulation procedure

The scripts are kept exactly as used in the lab project, where the folders are named `rtl/` (or `src/`), `tb/` and `sim/`. In this repository: design files -> `src/`, testbenches and run scripts -> `testbench/`, simulation outputs -> `simulation/`.

```sh
sh sim/run_all.sh                       # unit tests, controller, datapath steps, tb_top (golden model), board tests
sh sim/make_waves.sh                    # VCD files for GTKWave
```

## 6. Simulation results

PASS lines collected from the simulation logs in `simulation/` (full logs and VCD files are in that folder; waveform screenshots are in `evidence/`).

```
bonus: 85 instructions checked, 0 errors -> PASS
prog_b_alu: 11 instructions checked, 0 errors -> PASS
prog_c_mem: 11 instructions checked, 0 errors -> PASS
prog_d_branch: 46 instructions checked, 0 errors -> PASS
memfile: 16 instructions checked, 0 errors -> PASS
fib: 119 instructions checked, 0 errors -> PASS
test_ext: 22 instructions checked, 0 errors -> PASS
lab6_prog1: 11 instructions checked, 0 errors -> PASS
lab6_prog2: 9 instructions checked, 0 errors -> PASS
adder: 1004 tests, 0 errors -> PASS
alu: 16 vectors, 0 errors -> PASS
aludec: 0 errors -> PASS
ok    LEDG0 PASS after the last step: HEX = 00000001
board tables: 0 errors -> PASS
ok    memfile PASS LED with the bonus processor: HEX = 00000001
ok    memfile PASS LED with the exp6 processor: HEX = 00000001
controller: 11 rows, 0 errors -> PASS
controller (Exp. 6): 11 rows, 0 errors -> PASS
flopr/flopenr: 0 errors -> PASS
ok    PASS LED = 00000001
lab8_top: 0 errors -> PASS
maindec: 0 errors -> PASS
dmem: 0 errors -> PASS
mux2: 512 tests, 0 errors -> PASS
regfile: 0 errors -> PASS
signext/sl2: 0 errors -> PASS
```

## 7. Hardware implementation results

Compilation results per revision:

- Quartus revision lab5_main (rtl/ modules, PROG0 = memfile.dat, PROG1 = fib.dat): 5,598 logic elements, 3187 registers, 0 memory bits, 106 pins, Fmax = 51.88 MHz (Slow 1200 mV 85 C); 0 errors, 0 critical warnings.
- Quartus revision lab5_exp6 (exp6/ modules, PROG1 = test_ext.dat): 5,462 logic elements, 3187 registers, 0 memory bits, Fmax = 50.72 MHz; 0 errors, 0 critical warnings. Program with NAP_KIT/nap_lab5_exp6.bat, SW12 = 1, KEY1, run.
- Quartus revision lab5_bonus (extra/ modules, PROG1 = bonus.dat): 6,310 logic elements, 3189 registers, 0 memory bits, Fmax = 51.35 MHz; 0 errors, 0 critical warnings. On the board: SW12 = 1, KEY1, run; then SW15-13 = 100, SW4-0 = 10000 shows $s0 = 12345678 (the constant loaded with lui + ori).

Quartus reports (fit/map/sta summaries, pin files): `evidence/quartus/` (`lab5_bonus.fit.summary`, `lab5_bonus.flow.rpt`, `lab5_bonus.map.summary`, `lab5_bonus.pin`, `lab5_bonus.sta.summary`, `lab5_exp6.fit.summary`, `lab5_exp6.flow.rpt`, `lab5_exp6.map.summary` ...)

Board photos and screenshots (`evidence/`):

<img src="evidence/B_s0_12345678.jpg" width="260">
<img src="evidence/E5_fib_word15.jpg" width="260">
<img src="evidence/E5_pass_word21.jpg" width="260">
<img src="evidence/E6_word22.jpg" width="260">

All 4 evidence images: [evidence/](evidence/)

Block diagrams: [dp_A_fetch.png](evidence/diagrams/dp_A_fetch.png), [dp_B_add.png](evidence/diagrams/dp_B_add.png), [dp_B_addi.png](evidence/diagrams/dp_B_addi.png), [dp_C_lw.png](evidence/diagrams/dp_C_lw.png), [dp_C_sw.png](evidence/diagrams/dp_C_sw.png), [dp_D_beq.png](evidence/diagrams/dp_D_beq.png), [dp_D_j.png](evidence/diagrams/dp_D_j.png), [dp_full.png](evidence/diagrams/dp_full.png), [exp6_changes.png](evidence/diagrams/exp6_changes.png), [hierarchy.png](evidence/diagrams/hierarchy.png)

## 8. Problems encountered and solutions

Hardest bug and which testbench found it. Because every block had been unit-tested, the processor itself passed the step programs at the first run; the instructive bugs were the ones I injected. The worst one is the missing en in the register-file write enable: tb_top cannot find it at all (en = 1 in simulation), the processor passes every program, and on the board it would appear as 'random' wrong register values depending on how long the key is held. My board testbench tb_board_lab5 found it in one second (R[5] = 0x51 instead of 0xB). On the board alone this could have taken hours, since each attempt means a 3-minute compilation and the symptom does not point to the cause. The second lesson was the wrmux experiment: the self-checking testbench named the wrong signal at cycle 0, while the manual printout needed a line-by-line comparison.

## 9. Conclusion

The single-cycle MIPS processor was built from tested blocks, every testbench of the lab passes (run_all.sh), the manual trace of memfile matches Table 18, the self-checking testbench passes memfile and fib, all rows of the board tables were reproduced in simulation on the real board top level, and the three Quartus revisions compile at Fmax > 50 MHz. bne and ori were added with the regression test passing, and the bonus processor executes andi, slti, lui, jal and jr and still runs every earlier program.

## 10. Laboratory report

- [report/LAB5_DSD_VANTHAOMINH_EEEEIU22097.pdf](report/LAB5_DSD_VANTHAOMINH_EEEEIU22097.pdf)
