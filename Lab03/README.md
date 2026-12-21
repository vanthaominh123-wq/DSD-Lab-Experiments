# Lab 03 - Finite State Machines, Controller-Datapath Design and Memories

**FINITE STATE MACHINES, CONTROLLER-DATAPATH DESIGN AND MEMORIES (ROM, RAM) IN FPGA USING VERILOG AND VHDL**

Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7) | Language: Verilog + VHDL | Tools: Quartus Prime Lite 20.1, Icarus Verilog / ModelSim, GTKWave

## 1. Objectives

- Lab 3 puts the building blocks of Lab 2 under the control of finite state machines and adds memories. The following designs were written, simulated, compiled for the DE2-115 and prepared for the board:
- Exp. 1 - key_pulse: a 2-FF synchronizer and a falling-edge detector (one press = one clock pulse);
- Exp. 2 - the overlapping '1011' sequence detector as a Moore and as a Mealy machine, and the Moore machine in VHDL;
- Exp. 3 - a traffic-light controller structured as controller (FSM) + datapath (down-counting timer);
- Exp. 4 - a ROM holding a message with the student ID that scrolls across the eight 7-segment displays;
- Exp. 5 - a RAM pattern recorder and player: FSM + address / length registers + 16 x 8 RAM;

## 2. Design specifications

Experiments carried out in this lab:

1. Synchronizer and edge detector - one press, one pulse
2. Sequence detector "1011" - Moore and Mealy FSM
3. Traffic-light controller - controller + datapath
4. ROM - scrolling message on eight displays
5. RAM - pattern recorder and player

- Target: DE2-115, 50 MHz clock (CLOCK_50); inputs from SW17-0 and KEY3-0, outputs on HEX7-0, LEDR17-0 and LEDG8-0.
- Pin assignments: `src/quartus/*.qsf` (one revision per experiment); timing constraints: `src/quartus/*.sdc`.

## 3. Design methodology

One Quartus project lab3 (EP4CE115F29C7) contains all source files, the DE2-115 pin assignments and lab3.sdc (create_clock -period 20 ns on CLOCK_50). As in Lab 2, the project has one revision per experiment (lab3_ex1, lab3_ex2, lab3_ex2_vhdl, lab3_ex3, lab3_ex4, lab3_ex5) instead of changing the top-level entity by hand; each revision produces its own output_files/<revision>.sof, and the folder NAP_KIT contains a one-click programming script for every revision.
The student pack for this lab did not contain tb_lab3.v, so a self-checking testbench was written. It instantiates all five top levels at once, presses the keys and sets the switches exactly as in the test tables of the manual, and checks every expected value. The tick generators get small CLK_HZ values (Ex3: 20, Ex4: 16, Ex5: 8 clocks per second) so that whole minutes of board time are simulated in microseconds. The testbench was run with Icarus Verilog and ModelSim: 38 checks, RESULT 0 errors -> PASS. The VHDL version of Ex2 was simulated in ModelSim as a mixed-language design (VHDL Moore + Verilog Mealy and top level): RESULT 0 errors -> PASS.
Q1 - Why a synchronizer and an edge detector although the KEYs are debounced? Debouncing only removes the mechanical bounces. The KEY signal still changes at any moment, asynchronously to CLOCK_50, so the first flip-flop that samples it can become metastable; the second flip-flop gives it a full clock period (20 ns) to resolve. And a press lasts 100 - 300 ms = 5 - 15 million clocks: an FSM enabled by the level would take millions of steps per press. The edge detector turns every press into exactly one one-clock enable pulse.

Flow used for every experiment: write the module in HDL -> self-checking testbench in simulation -> waveform check in GTKWave -> compile the board top level in Quartus -> program the DE2-115 over USB-Blaster (JTAG) -> fill the board test table and take photos.

## 4. Source code description

| File | Description |
|---|---|
| `src/debounce.v` | DSD Lab 3 - debounce (question of Experiment 1 / additional exercise 1) |
| `src/key_pulse.v` | DSD Lab 3 - key_pulse : synchronizer + falling-edge detector for a push-button |
| `src/lab3_common.v` | DSD Lab 3 - common modules (from Lab 2): hex7seg and tick_gen |
| `src/lab3_ex1.v` | DSD Lab 3 - Experiment 1 : Input conditioning - synchronizer and |
| `src/lab3_ex2.v` | DSD Lab 3 - Experiment 2 : Sequence detector "1011" (overlapping) |
| `src/lab3_ex2_vhdl.v` | DSD Lab 3 - Experiment 2, VHDL version : same top level as lab3_ex2, but the |
| `src/lab3_ex3.v` | DSD Lab 3 - Experiment 3 : Traffic-light controller |
| `src/lab3_ex4.v` | DSD Lab 3 - Experiment 4 : ROM - scrolling message on the 8 HEX displays |
| `src/lab3_ex5.v` | DSD Lab 3 - Experiment 5 : RAM - pattern recorder and player |
| `src/seq1011_moore_vhd.vhd` | DSD Lab 3 - Experiment 2 (VHDL exercise) : Moore "1011" detector in VHDL |
| `src/homework/A1_gates3.v` | A1 - All basic gates with three inputs (built-in primitives) |
| `src/homework/A2_nand_universal.v` | A2 - NAND is a universal gate: NOT, AND, OR, NOR and XOR built from 2-input NAND gates only |
| `src/homework/A3_nor_universal.v` | A3 - NOR is also universal: NOT, OR, AND, NAND and XNOR built from 2-input NOR gates only |
| `src/homework/A4_range_detect.v` | A4 - Range detector (book Example 3.2): z1 = 1 when 3 < N <= 8 or 10 <= N < 15 |
| `src/homework/A5_pos_nor.v` | A5 - Product of sums with NOR gates only (book Example 3.1) |
| `src/homework/A6_majority.v` | A6 - 3-input majority circuit (book Example 3.5): z = ab + ac + bc |
| `src/homework/A7_parity.v` | A7 - Even parity generator (4 data bits) and parity checker (4 data bits + parity bit) |
| `src/homework/A8_tristate.v` | A8 - Tri-state buffers (book Section 3.1: bufif0, bufif1, notif0, notif1) |
| `src/homework/B10_mult4x4.v` | B10 - 4 x 4 unsigned array multiplier (book Section 6.4): 16 AND gates and three rows of 4-bit adders |
| `src/homework/B11_bcd_adder.v` | B11 - One-digit BCD adder (book Section 8.1, addition with sum correction) |
| `src/homework/B12_inc_neg.v` | B12 - 4-bit incrementer (half-adder chain) and two's complement negator (invert, then increment) |
| `src/homework/B1_ha_nand.v` | B1 - Half adder with 2-input NAND gates only (5 gates) |
| `src/homework/B2_fa_from_ha.v` | B2 - Gate-level half adder and full adder built from two half adders and an OR gate |
| `src/homework/B3_fa_nand9.v` | B3 - Full adder with nine 2-input NAND gates |
| `src/homework/B4_subtractors.v` | B4 - Half subtractor and full subtractor (difference d = a - b - bin, borrow out bout) |
| `src/homework/B5_rca.v` | B5 - 4-bit ripple-carry adder (Lab 1 Experiment 4) and 8-bit adder from two 4-bit adders |
| `src/homework/B6_addsub4.v` | B6 - 4-bit adder/subtractor (book Section 5.2): m = 0 -> s = a + b, m = 1 -> s = a - b = a + ~b + 1 |
| `src/homework/B7_cla4.v` | B7 - 4-bit carry-lookahead adder (book Section 4.2), two-level carry logic |
| `src/homework/B8_comparator.v` | B8 - 4-bit magnitude comparator (extension of book Example 3.4, Equation 3.2) |
| `src/homework/B9_mult2x2.v` | B9 - 2 x 2 unsigned array multiplier: 4 AND gates (partial products) and 2 half adders |
| `src/homework/C10_gray.v` | C10 - Binary-to-Gray and Gray-to-binary code converters (4 bits) |
| `src/homework/C11_shifter.v` | C11 - 4-bit logical left barrel shifter (book Section 17.5): y = a << sh, sh = 0..3 |
| `src/homework/C12_alu4.v` | C12 - 4-bit ALU (book Section 17.6), the heart of a CPU |
| `src/homework/C1_mux2.v` | C1 - Gate-level 2:1 multiplexer (Lab 1 Experiment 5) and a 4-bit wide 2:1 multiplexer |
| `src/homework/C2_mux4.v` | C2 - 4:1 multiplexer: (a) two-level AND-OR gates, (b) tree of three 2:1 multiplexers (uses mux2_gl, C1) |
| `src/homework/C3_mux8_16.v` | C3 - 8:1 multiplexer from two 4:1 + one 2:1, and 16:1 multiplexer from five 4:1 (Lab 1 Experiment 7) |
| `src/homework/C4_mux_function.v` | C4 - Implementing a Boolean function with a multiplexer (book Examples 2.12 - 2.13, map-entered variable) |
| `src/homework/C5_demux4.v` | C5 - 1:4 demultiplexer: the input d is routed to output y[s]; the other outputs are 0 |
| `src/homework/C6_decoders.v` | C6 - Decoders with enable: 2:4, 3:8 (book Example 3.3, Table 2.7) and 4:16 built from two 3:8 |
| `src/homework/C7_fa_decoder.v` | C7 - Full adder from a 3:8 decoder and two OR gates (book Example 2.15: a decoder generates all minterms) |
| `src/homework/C8_encoders.v` | C8 - 8:3 encoder (book Equation 2.13) and 4:2 priority encoder with a valid output |
| `src/homework/C9_seg7.v` | C9 - BCD to 7-segment decoder for the DE2-115 HEX displays (segments are ACTIVE LOW: 0 = on) |
| `src/homework/D1_sr_latch.v` | D1 - SR latches built from cross-coupled gates (book Figure 2.27). Every gate has a 1 ns delay (#1) |
| `src/homework/D2_gated_latch.v` | D2 - Gated (clocked) SR latch and gated D latch (level sensitive: transparent while en = 1) |
| `src/homework/D3_dff_ms.v` | D3 - Positive-edge-triggered master-slave D flip-flop made of two D latches (uses d_latch_gl, D2) |
| `src/homework/D4_dff_6nand.v` | D4 - Edge-triggered D flip-flop with six NAND gates and asynchronous active-low preset / clear |
| `src/homework/D5_jk_t_ff.v` | D5 - JK flip-flop and T flip-flop built from dff_gl (D4) plus gates |
| `src/homework/E10_gray_cnt.v` | E10 - 3-bit Gray-code counter: 000 001 011 010 110 111 101 100 000 ... (one bit changes per clock) |
| `src/homework/E11_lfsr4.v` | E11 - 4-bit linear-feedback shift register (polynomial x^4 + x^3 + 1): q <= {q[2:0], q[3] ^ q[2]} |
| `src/homework/E1_reg4.v` | E1 - 4-bit register with load enable and asynchronous clear: q <= load ? din : q |
| `src/homework/E2_shift_sipo.v` | E2 - 4-bit serial-in parallel-out shift register (book Section 17.8): q <= {q[2:0], sin}, sout = q[3] |
| `src/homework/E3_univ_shift.v` | E3 - 4-bit universal shift register (like the 74194), uses mux4_gl (C2) and dff_gl (D4) |
| `src/homework/E4_ripple_cnt.v` | E4 - 4-bit asynchronous (ripple) up counter: every stage toggles (d = qn) and is clocked by the |
| `src/homework/E5_sync_cnt.v` | E5 - 4-bit synchronous up counter with enable and terminal count, built from T flip-flops (D5) |
| `src/homework/E6_down_cnt_jk.v` | E6 - Modulo-8 count-down counter with JK flip-flops (book Section 2.4.1, Equation 2.19) |
| `src/homework/E7_bcd_cnt.v` | E7 - BCD (modulo-10) synchronous up counter with T flip-flops: 0, 1, ..., 9, 0, ... |
| `src/homework/E8_ring_johnson.v` | E8 - 4-bit ring counter and 4-bit Johnson counter (book Table 2.11), q = {y1, y2, y3, y4} |
| `src/homework/E9_seq_counter.v` | E9 - Counter with an arbitrary sequence (book Example 3.21, Table 3.2), q = {y1, y2, y3, y4}, y4 = LSB |
| `src/homework/F1_moore101.v` | F1 - Moore sequence detector for "101" (overlapping), gate level with D flip-flops |
| `src/homework/F2_mealy101.v` | F2 - Mealy sequence detector for "101" (overlapping): only three states |
| `src/homework/F3_serial_adder.v` | F3 - Serial adder (book Section 4.6): one full adder plus a D flip-flop that remembers the carry |
| `src/homework/G1_lab1_buggy.v` | G1 - Code copied from the Lab 1 manual. It contains bugs. Find them all, fix them, and prove the fix by simula |
| `src/homework/G1_lab1_fixed.v` | G1 - Corrected copy of the Lab 1 reference code (all bugs fixed - see the bug table in the report) |
| `src/homework/G2_accumulator.v` | G2 - Capstone: a 4-bit accumulator datapath, the core of a simple CPU |

Testbenches (`testbench/`): `tb_A1.v`, `tb_A2.v`, `tb_A3.v`, `tb_A4.v`, `tb_A5.v`, `tb_A6.v`, `tb_A7.v`, `tb_A8.v`, `tb_B1.v`, `tb_B10.v`, `tb_B11.v`, `tb_B12.v`, `tb_B2.v`, `tb_B3.v`, `tb_B4.v`, `tb_B5a.v`, `tb_B5b.v`, `tb_B6.v`, `tb_B7.v`, `tb_B8.v`, `tb_B9.v`, `tb_C1.v`, `tb_C10.v`, `tb_C11.v`, `tb_C12.v`, `tb_C2.v`, `tb_C3a.v`, `tb_C3b.v`, `tb_C4.v`, `tb_C5.v`, `tb_C6a.v`, `tb_C6b.v`, `tb_C6c.v`, `tb_C7.v`, `tb_C8a.v`, `tb_C8b.v`, `tb_C9.v`, `tb_D1.v`, `tb_D2.v`, `tb_D3.v`, `tb_D4.v`, `tb_D4_setup.v`, `tb_D5.v`, `tb_E1.v`, `tb_E10.v`, `tb_E11.v`, `tb_E2.v`, `tb_E3.v`, `tb_E4.v`, `tb_E5.v`, `tb_E6.v`, `tb_E7.v`, `tb_E8.v`, `tb_E9.v`, `tb_F1.v`, `tb_F2.v`, `tb_F3.v`, `tb_G1.v`, `tb_G1_mux_extra.v`, `tb_G2.v`, `tb_debounce.v`, `tb_ex2_vhdl.v`, `tb_lab3.v`

## 5. Simulation procedure

The scripts are kept exactly as used in the lab project, where the folders are named `rtl/` (or `src/`), `tb/` and `sim/`. In this repository: design files -> `src/`, testbenches and run scripts -> `testbench/`, simulation outputs -> `simulation/`.

```sh
vsim -do modelsim_verilog.do            # Verilog testbenches
vsim -do modelsim_vhdl.do               # VHDL version of Experiment 2
cd homework && sh run.sh                # Lab 3 homework testbenches (Icarus Verilog)
```

## 6. Simulation results

PASS lines collected from the simulation logs in `simulation/` (full logs and VCD files are in that folder; waveform screenshots are in `evidence/`).

```
RESULT 0 errors -> PASS
# RESULT 0 errors -> PASS
PASS  EX1 after reset: counters = 0
PASS  EX1 five presses -> presses = 05 (independent of duration)
PASS  EX1 exactly one one-clock pulse per press
PASS  EX1 level counter = number of clocks the key was held
PASS  EX1 KEY0 clears both counters
PASS  EX2 HEX5-4 = 03 detections
PASS  EX2 LEDR[7:0] = 1011 1011
PASS  EX3 after reset: state 0 (NS green), HEX0 = 8
PASS  EX3 full cycle 0-1-2-3-4-5 with 8, 2, 1, 8, 2, 1 s (22 s)
PASS  EX3 KEY1 in NS green: request pending (LEDG4 on)
PASS  EX3 at the next second HEX0 jumps from 7 to 2
PASS  EX3 yellow starts after 2 s, request cleared (LEDG4 off)
PASS  EX3 KEY1 with 2 s left in EW green: no shortening (8 s)
PASS  EX3 SW17 = 1: same sequence ten times faster
PASS  EX3 every clock: one lamp per road, never green/yellow on both
PASS  EX4 after reset all displays blank
PASS  EX4 message trace printed (W4 lines)
PASS  EX4 after 5 characters HEX4-HEX0 = H E L L O
PASS  EX4 after 31 characters HEX7-3 = 2 2 0 9 7 (end of the ID), address wraps to 0
PASS  EX4 speed 1, 2, 4, 8 characters per second
PASS  EX4 SW2 = 1 pauses the scrolling
PASS  EX5 after reset: REC, len = 00, addr = 0
PASS  EX5 three words stored: len = 03, address = 3
PASS  EX5 we is high for exactly one clock per store
PASS  EX5 SW17 = 1: PLAY (LEDG1 on)
PASS  EX5 playback 3C A5 81 3C ... in a loop
PASS  EX5 one more word: len = 04
PASS  EX5 playback 3C A5 81 0F 3C ...
PASS  EX5 len = 16 (10 hex): LEDG2 full
PASS  EX5 further KEY1 presses are ignored when full
PASS  EX5 KEY0 clears the memory (len = 00)
PASS  EX5 PLAY is not entered with an empty memory
PASS  EX5 read-first: during the write dout shows the OLD word 3C
PASS  EX5 the new word 55 is read back
```

## 7. Hardware implementation results

Quartus compilation summary (from the report):

| Revision | Logic elements | Registers | Memory bits | Pins | Fmax (Slow 1200mV 85C) |
|---|---|---|---|---|---|
| lab3_ex1 | 89 | 46 | 0 | 106 | 161.92 MHz |
| lab3_ex2 | 53 | 28 | 0 | 106 | 112.68 MHz |
| lab3_ex2_vhdl | 53 | 28 | 0 | 106 | 112.68 MHz |
| lab3_ex3 | 132 | 64 | 0 | 106 | 206.44 MHz |
| lab3_ex4 | 259 | 155 | 0 | 106 | 160.46 MHz |
| lab3_ex5 | 118 | 45 | 128 | 106 | 178.6 MHz |

Quartus reports (fit/map/sta summaries, pin files): `evidence/quartus/` (`lab3_ex1.fit.summary`, `lab3_ex1.flow.rpt`, `lab3_ex1.map.summary`, `lab3_ex1.pin`, `lab3_ex1.sta.summary`, `lab3_ex2.fit.summary`, `lab3_ex2.flow.rpt`, `lab3_ex2.map.summary` ...)

Board photos and screenshots (`evidence/`):

<img src="evidence/H1_ex1.jpg" width="260">
<img src="evidence/H2a_ex2.jpg" width="260">
<img src="evidence/H2b_ex2.jpg" width="260">
<img src="evidence/H3a_ex3.jpg" width="260">
<img src="evidence/H3b_ex3.jpg" width="260">
<img src="evidence/H4a_ex4.jpg" width="260">

All 9 evidence images: [evidence/](evidence/)

Block diagrams: [blk_keypulse.png](evidence/diagrams/blk_keypulse.png), [blk_recorder.png](evidence/diagrams/blk_recorder.png), [blk_scroller.png](evidence/diagrams/blk_scroller.png), [blk_traffic.png](evidence/diagrams/blk_traffic.png), [fsm_mealy.png](evidence/diagrams/fsm_mealy.png), [fsm_moore.png](evidence/diagrams/fsm_moore.png), [fsm_recorder.png](evidence/diagrams/fsm_recorder.png), [fsm_traffic.png](evidence/diagrams/fsm_traffic.png)

## 8. Problems encountered and solutions

The synchronizer must come first, before the debouncer: the debouncer compares the input with its output and restarts a counter - this logic must see a signal that is already in the clock domain. If the raw switch drove the comparator, several flip-flops of the counter could sample different values of a metastable or changing input in the same clock and the counter could jump to a wrong value.
Bouncing SW0 and the Mealy output. z_mealy = (st == S3) & SW0 is combinational from the switch, so in state S3 LEDG1 would flicker with every bounce of SW0 (too fast to see on the LED, but any logic using z would see several pulses). Remedies: synchronize and debounce x before the FSM, and register the Mealy output (z_reg <= (st == S3) & x at the enabling edge) - this makes it glitch-free but one clock later, i.e. effectively a Moore output.
KEY1 during yellow or all-red. ped sets req at any time. req is only cleared when a yellow phase starts, so a request made during yellow or all-red stays pending and, at the first tick of the next green phase (the other road), t = 8 > T_SHORT and that green is immediately cut to 2 s. The request is thus applied to the wrong phase and the other road gets only 2 s of green - not the intended behaviour. Proposed change: accept a request only during a green phase (a pedestrian who presses during yellow or red is already served by the next red of that road):

## 9. Conclusion

All five experiments and the VHDL version were completed, verified with a self-checking testbench (38 checks, 0 errors) and compiled for the DE2-115. The lab showed the complete RTL flow on small but complete systems: every asynchronous input is synchronized and turned into a one-clock event, FSMs are written in the three-block style and recognised by the synthesis tool, a design is split into a controller and a datapath that talk through named control and status signals, and memories are written so that Quartus can map them into M9K blocks. Two practical lessons came from reading the reports instead of only the simulation: Quartus did not extract the traffic-light FSM while the state was passed to a function, and the small ROM was placed in logic unless a romstyle attribute is given.

## 10. Laboratory report

- [report/Lab3DSD_VANTHAOMINH_EEEEIU22097_Report.pdf](report/Lab3DSD_VANTHAOMINH_EEEEIU22097_Report.pdf)
- [report/Lab3_Homework_Report.pdf](report/Lab3_Homework_Report.pdf)
