# Lab 02 - Arithmetic, Display and Sequential Building Blocks

**ARITHMETIC, DISPLAY AND SEQUENTIAL BUILDING BLOCKS IN FPGA USING VERILOG AND VHDL**

Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) | Language: Verilog + VHDL | Tools: Quartus Prime Lite 20.1, Icarus Verilog / ModelSim, GTKWave

## 1. Objectives

- Lab 2 moves the circuits of the homework from the simulator to the DE2-115 board and introduces the clock. The following blocks were designed, simulated and implemented:
- a hexadecimal 7-segment decoder and a multi-digit display (Exp. 1);
- a 4-bit ALU with Zero, Carry, Overflow and Negative flags (Exp. 2);
- storage elements: D latch, D flip-flops with asynchronous and synchronous reset, register with load enable (Exp. 3);
- a clock-enable (tick) generator, cascaded BCD counters and a MM:SS stopwatch on one 50 MHz clock (Exp. 4);
- shift registers: a Knight Rider light bar and an 8-bit LFSR (Exp. 5);

## 2. Design specifications

Experiments carried out in this lab:

1. Hex-to-7-segment decoder and multi-digit display
2. 4-bit ALU with status flags
3. Latch versus flip-flop, reset styles, register with enable
4. Clock enables, BCD counters and a stopwatch
5. Shift registers - Knight Rider and LFSR
6. VHDL counter in a mixed-language design
7. PWM LED dimmer

- Target: DE2-115, 50 MHz clock (CLOCK_50); inputs from SW17-0 and KEY3-0, outputs on HEX7-0, LEDR17-0 and LEDG8-0.
- Pin assignments: `src/quartus/*.qsf` (one revision per experiment); timing constraints: `src/quartus/*.sdc`.

## 3. Design methodology

Following section II.0 of the manual, one Quartus project lab2 contains all source files; each module is written once and reused (hex7seg from Exp. 1 and tick_gen from Exp. 4 are used by later experiments). Instead of changing the top-level entity before every compilation, the project has one revision per experiment (lab2_ex1 ... lab2_ex6, lab2_bonus_pwm). Every revision has its own top-level entity and its own programming file output_files/<revision>.sof, so any experiment can be loaded onto the board without recompiling. All revisions use the DE2-115 pin assignment file and the timing constraint lab2.sdc (create_clock 20 ns on CLOCK_50).
Simulation: the testbench of the student pack, tb_lab2.v, was run with Icarus Verilog and ModelSim on the completed code, and tb_bcd_vhd.vhd (VHDL-2008) was run with ModelSim. Both report PASS with 0 errors:
Transcript of tb_lab2.v (top) and tb_bcd_vhd.vhd in ModelSim (bottom)

Flow used for every experiment: write the module in HDL -> self-checking testbench in simulation -> waveform check in GTKWave -> compile the board top level in Quartus -> program the DE2-115 over USB-Blaster (JTAG) -> fill the board test table and take photos.

## 4. Source code description

| File | Description |
|---|---|
| `src/bcd_counter_vhd.vhd` | DSD Lab 2 - Experiment 6 (VHDL exercise) : BCD counter in VHDL |
| `src/lab2_bonus_pwm.v` | DSD Lab 2 - Additional exercise : PWM LED dimmer |
| `src/lab2_ex1.v` | DSD Lab 2 - Experiment 1 : Hex-to-7-segment decoder and multi-digit display |
| `src/lab2_ex2.v` | DSD Lab 2 - Experiment 2 : 4-bit ALU with status flags (Z, C, V, N) |
| `src/lab2_ex3.v` | DSD Lab 2 - Experiment 3 : Latch versus flip-flop, asynchronous versus |
| `src/lab2_ex4.v` | DSD Lab 2 - Experiment 4 : Clock-enable (tick) generator, BCD counters, |
| `src/lab2_ex5.v` | DSD Lab 2 - Experiment 5 : Shift registers - "Knight Rider" light bar and |
| `src/lab2_ex6.v` | DSD Lab 2 - Experiment 6 : mixed-language design |

Testbenches (`testbench/`): `tb_bcd_vhd.vhd`, `tb_lab2.v`, `tb_lab2_waves.v`

## 5. Simulation procedure

The scripts are kept exactly as used in the lab project, where the folders are named `rtl/` (or `src/`), `tb/` and `sim/`. In this repository: design files -> `src/`, testbenches and run scripts -> `testbench/`, simulation outputs -> `simulation/`.

```sh
vsim -do modelsim_verilog.do            # Verilog testbench tb_lab2.v
vsim -do modelsim_vhdl.do               # VHDL counter testbench
```

## 6. Simulation results

PASS lines collected from the simulation logs in `simulation/` (full logs and VCD files are in that folder; waveform screenshots are in `evidence/`).

```
RESULT: 0 errors -> PASS
```

## 7. Hardware implementation results

Quartus compilation summary (from the report):

| Revision | Logic elements | Registers | Pins | Fmax (Slow 1200mV 85C) |
|---|---|---|---|---|
| lab2_ex1 | 56 | 0 | 106 | no clock path |
| lab2_ex2 | 64 | 0 | 106 | no clock path |
| lab2_ex3 | 16 | 10 | 106 | no clock path |
| lab2_ex4 | 141 | 62 | 106 | 183.52 MHz (CLOCK_50) |
| lab2_ex5 | 219 | 108 | 106 | 173.07 MHz (CLOCK_50) |
| lab2_ex6 | 141 | 61 | 106 | 168.1 MHz (CLOCK_50) |
| lab2_bonus_pwm | 153 | 8 | 106 | 462.96 MHz (CLOCK_50) |

Quartus reports (fit/map/sta summaries, pin files): `evidence/quartus/` (`lab2_bonus_pwm.fit.summary`, `lab2_bonus_pwm.flow.rpt`, `lab2_bonus_pwm.map.summary`, `lab2_bonus_pwm.pin`, `lab2_bonus_pwm.sta.summary`, `lab2_ex1.fit.summary`, `lab2_ex1.flow.rpt`, `lab2_ex1.map.summary` ...)

Board photos and screenshots (`evidence/`):

<img src="evidence/Lab2_ex6_RTL_Viewer.png" width="260">
<img src="evidence/report_figures/image1.png" width="260">
<img src="evidence/report_figures/image10.png" width="260">
<img src="evidence/report_figures/image11.png" width="260">
<img src="evidence/report_figures/image2.png" width="260">
<img src="evidence/report_figures/image3.png" width="260">

All 12 evidence images: [evidence/](evidence/)

Block diagrams: [Lab2_ex6_RTL_Viewer.png](evidence/diagrams/Lab2_ex6_RTL_Viewer.png), [blk_bonus.png](evidence/diagrams/blk_bonus.png), [blk_ex1.png](evidence/diagrams/blk_ex1.png), [blk_ex2.png](evidence/diagrams/blk_ex2.png), [blk_ex3.png](evidence/diagrams/blk_ex3.png), [blk_ex4.png](evidence/diagrams/blk_ex4.png), [blk_ex5.png](evidence/diagrams/blk_ex5.png), [blk_ex6.png](evidence/diagrams/blk_ex6.png), [blk_regen.png](evidence/diagrams/blk_regen.png)

## 8. Problems encountered and solutions

Gating the clock with an AND gate (clk & en) is forbidden because a glitch on en while clk = 1 creates an extra clock edge, the AND gate adds delay so the gated clock is skewed against the other flip-flops, and the gated signal leaves the dedicated global clock network, so the timing analysis is no longer reliable. Cyclone IV registers have a dedicated clock-enable input that implements the multiplexer for free.

## 9. Conclusion

All six experiments and one additional exercise were completed, simulated with the testbenches of the student pack (all PASS) and compiled for the DE2-115. Simulation proves that the logic is correct for every input, quickly and with full visibility of internal signals; it also allows tricks such as running the stopwatch with CLK_HZ = 1000. The FPGA adds what the simulator cannot show: real pin assignments, compiler messages (latches, unconstrained clocks), the resources and the maximum frequency of the real circuit, and real clocks and buttons, where a design can only be observed through LEDs and displays. The most important lessons were to avoid unintended latches with complete assignments, to keep one clock and build slow events with clock enables, and to reuse parameterized modules - in Verilog or in VHDL.

## 10. Laboratory report

- [report/Lab2_VANTHAOMINH_EEEEIU22097.pdf](report/Lab2_VANTHAOMINH_EEEEIU22097.pdf)
