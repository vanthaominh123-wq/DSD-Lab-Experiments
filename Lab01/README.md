# Lab 01 - Basic Combinational Logic Circuits

**IMPLEMENTATION OF BASIC COMBINATIONAL LOGIC CIRCUITS IN FPGA USING VERILOG**

Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) | Language: Verilog | Tools: Quartus Prime Lite 20.1, Icarus Verilog / ModelSim, GTKWave

## 1. Objectives

- This lab implements basic combinational logic circuits in Verilog HDL and verifies them both in simulation and on the DE2-115 FPGA kit. For every experiment:
- the circuit is described in three modelling styles: dataflow, behavioral and gate level (structural);
- a top-level module maps the circuit onto the switches, push-buttons, LEDs and 7-segment displays of the DE2-115;
- a testbench checks all models against the expected truth table (homework 3);
- the FPGA implementation results and the simulation results are analysed.
- Experiments: (1) all logic gates, (2) half adder, (3) full adder, (4) 4-bit ripple carry adder, (5) 2:1 multiplexer, (6) 4:1 multiplexer, (7) 16:1 multiplexer built from five 4:1 multiplexers.

## 2. Design specifications

Experiments carried out in this lab:

1. All logic gates
2. Half adder
3. Full adder
4. 4-bit ripple carry adder
5. 2:1 multiplexer
6. 4:1 multiplexer
7. 16:1 multiplexer from five 4:1 multiplexers

- Target: DE2-115, 50 MHz clock (CLOCK_50); inputs from SW17-0 and KEY3-0, outputs on HEX7-0, LEDR17-0 and LEDG8-0.
- Pin assignments: `src/quartus/*.qsf` (one revision per experiment); timing constraints: `src/quartus/*.sdc`.

## 3. Design methodology

Instead of seven separate top-level modules (one per experiment, as in the handout), a single top-level module lab1_top instantiates every model of every experiment. The experiment and the model are selected with the push-buttons, so all experiments can be demonstrated with one programming of the kit. The selected experiment and model are always shown on the 7-segment displays, and the red LEDs mirror the switches so the applied inputs are visible.
The push-buttons are synchronised to CLOCK_50 and debounced (20 ms) by key_press; one press gives a single one-clock pulse. Only this control logic is sequential: the circuits under test are purely combinational and react to the switches immediately.

Flow used for every experiment: write the module in HDL -> self-checking testbench in simulation -> waveform check in GTKWave -> compile the board top level in Quartus -> program the DE2-115 over USB-Blaster (JTAG) -> fill the board test table and take photos.

## 4. Source code description

| File | Description |
|---|---|
| `src/board_helpers.v` | Helper modules for the DE2-115 demo top level |
| `src/ex1_allgates.v` | Lab 1 - Experiment 1 : All basic logic gates (AND, OR, NOT, NAND, NOR, XOR, XNOR) |
| `src/ex2_half_adder.v` | Lab 1 - Experiment 2 : Half adder   S = a ^ b ,  Cout = a & b |
| `src/ex3_full_adder.v` | Lab 1 - Experiment 3 : Full adder |
| `src/ex4_ripple_adder.v` | Lab 1 - Experiment 4 : 4-bit ripple carry adder   {Cout,S} = A + B + Cin |
| `src/ex5_mux21.v` | Lab 1 - Experiment 5 : 2-to-1 multiplexer   y = sel ? i1 : i0 |
| `src/ex6_mux41.v` | Lab 1 - Experiment 6 : 4-to-1 multiplexer |
| `src/ex7_mux161.v` | Lab 1 - Experiment 7 : 16-to-1 multiplexer, structural, built from FIVE |
| `src/lab1_top.v` | DSD Lab 1 - Basic Combinational Logic Circuits |

Testbenches (`testbench/`): `tb_ex1_allgates.v`, `tb_ex2_half_adder.v`, `tb_ex3_full_adder.v`, `tb_ex4_ripple_adder.v`, `tb_ex5_mux21.v`, `tb_ex6_mux41.v`, `tb_ex7_mux161.v`, `tb_lab1_top.v`

## 5. Simulation procedure

The scripts are kept exactly as used in the lab project, where the folders are named `rtl/` (or `src/`), `tb/` and `sim/`. In this repository: design files -> `src/`, testbenches and run scripts -> `testbench/`, simulation outputs -> `simulation/`.

```sh
cd sim && sh run_all_iverilog.sh      # Icarus Verilog, every tb_ex*.v, prints RESULT exN PASS
vsim -do modelsim_run.do                # optional: ModelSim / Questa
```

## 6. Simulation results

PASS lines collected from the simulation logs in `simulation/` (full logs and VCD files are in that folder; waveform screenshots are in `evidence/`).

```
RESULT ex1 PASS  vectors=4  errors=0
RESULT ex2 PASS  vectors=4  errors=0
RESULT ex3 PASS  vectors=8  errors=0
RESULT ex4 PASS  vectors=512  errors=0
RESULT ex5 PASS  vectors=8  errors=0
RESULT ex6 PASS  vectors=64  errors=0
RESULT ex7 PASS  vectors=1552  errors=0
```

## 7. Hardware implementation results

Quartus compilation summary (from the report):

| Item | Result |
|---|---|
| Quartus version | 20.1.1 Build 720 11/11/2020 SJ Lite Edition |
| Device | EP4CE115F29C7 |
| Total logic elements | 373 / 114,480 ( < 1 % ) |
| Dedicated logic registers | 106 / 114,480 ( < 1 % ) |
| Total pins | 106 / 529 ( 20 % ) |
| Memory bits / PLLs | 0 / 3,981,312 ( 0 % ) / 0 / 4 ( 0 % ) |
| Fmax (CLOCK_50, slow 85 C model) | 85.87 MHz |
| Timing requirement 50 MHz | Met (worst-case setup slack > 0) |
| Compilation | 0 errors |

Quartus reports (fit/map/sta summaries, pin files): `evidence/quartus/` (`Lab1.fit.summary`, `Lab1.flow.rpt`, `Lab1.map.summary`, `Lab1.pin`, `Lab1.sta.summary`)

Board photos and screenshots (`evidence/`):

<img src="evidence/Quartus_Lab1_Compilation_Report.png" width="260">
<img src="evidence/report_figures/image1.png" width="260">
<img src="evidence/report_figures/image10.png" width="260">
<img src="evidence/report_figures/image11.png" width="260">
<img src="evidence/report_figures/image12.png" width="260">
<img src="evidence/report_figures/image13.png" width="260">

All 15 evidence images: [evidence/](evidence/)

Block diagrams: [Quartus_Lab1_Compilation_Report.png](evidence/diagrams/Quartus_Lab1_Compilation_Report.png), [sch_ex1.png](evidence/diagrams/sch_ex1.png), [sch_ex2.png](evidence/diagrams/sch_ex2.png), [sch_ex3.png](evidence/diagrams/sch_ex3.png), [sch_ex4.png](evidence/diagrams/sch_ex4.png), [sch_ex5.png](evidence/diagrams/sch_ex5.png), [sch_ex6.png](evidence/diagrams/sch_ex6.png), [sch_ex7.png](evidence/diagrams/sch_ex7.png)

## 8. Problems encountered and solutions

Simulation vs. FPGA: every testbench reports PASS with 0 errors, and the outputs observed on the LEDs and 7-segment displays agree with the truth tables of section III, so the designs behave the same in simulation and in hardware.
Dataflow: continuous assignments (assign) describe the Boolean equations directly; short and close to the mathematical form, best for small combinational functions and arithmetic ('+').
Behavioral: always @(*) with if/case describes what the circuit does, not how it is built; easiest to read for truth-table-like functions. Every output must be assigned on every path, otherwise a latch is inferred.
Gate level (structural): instantiates primitives or modules and wires them together; it mirrors the schematic exactly and supports hierarchy (experiments 4 and 7 reuse verified modules), but is longer to write.

## 9. Conclusion

All seven combinational circuits were described in dataflow, behavioral and gate-level Verilog, verified with self-checking testbenches (all PASS) and implemented on the DE2-115 board using one top-level design in which the experiment and the model are chosen with the push-buttons. The lab shows that the three modelling styles give the same function, and that a testbench comparing several models against each other quickly reveals coding mistakes such as the ones found in the reference code.

## 10. Laboratory report

- [report/LAB1_EEEEIU22097_DSD.pdf](report/LAB1_EEEEIU22097_DSD.pdf)
