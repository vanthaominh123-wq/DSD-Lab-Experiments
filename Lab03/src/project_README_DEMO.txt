LAB 3 - DE2-115 DEMO GUIDE  (Van Thao Minh - EEEEIU22097)
==========================================================

Open : Desktop shortcut "Lab3 Quartus (DE2-115)"  (lab3.qpf)
Choose the revision in the Quartus toolbar (lab3_ex1 ... lab3_ex5, lab3_ex2_vhdl).
Program : double-click NAP_KIT\nap_<revision>.bat  (USB-Blaster [USB-0])
          or Tools > Programmer > output_files\<revision>.sof > Start.
KEY3 = reset in every experiment.

EX1  lab3_ex1  key_pulse: synchronizer + edge detector
     KEY1 = press, KEY0 = clear.  HEX1-0 = number of presses (+1 per press, however long),
     HEX7-4 = upper 16 bits of the held-clock counter (about +0x02FB per second held),
     LEDG0 = pulse (20 ns, invisible), LEDG1 = KEY1 held.

EX2  lab3_ex2 / lab3_ex2_vhdl  "1011" detector (Moore + Mealy)
     SW0 = bit x, KEY1 = clock in the bit.  HEX0 = Moore state, HEX2 = Mealy state,
     LEDG0 = Moore z, LEDG1 = Mealy z (on BEFORE pressing for the last 1),
     HEX5-4 = detections, LEDR7-0 = last 8 bits.
     Test: 1 0 1 1 0 1 1 1 0 1 1 -> 3 detections, LEDR = 1011 1011.

EX3  lab3_ex3  traffic light (controller + datapath)
     NS road: LEDR17 = red, LEDR16 = yellow, LEDG7 = green;  EW road: LEDR1 = red, LEDR0 = yellow, LEDG0 = green.
     HEX0 = seconds left, HEX4 = state (0..5),
     KEY1 = pedestrian request (LEDG4), SW17 = 10x faster.
     Cycle 8-2-1-8-2-1 s = 22 s. Press KEY1 at t=7 in NS green -> t jumps to 2.

EX4  lab3_ex4  ROM message scroller
     "HELLO dSd LAb3 - EEEEIU22097" scrolls on HEX7-0.  SW1-0 = speed (1/2/4/8 char/s),
     SW2 = pause (LEDG0 on), LEDR4-0 = ROM address (0..30).

EX5  lab3_ex5  RAM recorder / player
     SW7-0 = data, KEY1 = store, SW17 = 0 record / 1 play, KEY0 = clear.
     LEDG0 = REC, LEDG1 = PLAY, LEDG2 = full (16 words), HEX7-6 = length, HEX4 = address,
     HEX1-0 = RAM output, LEDR7-0 = SW7-0 while recording / RAM data while playing. Store 3C, A5, 81 then SW17=1 -> 3C A5 81 3C ...

Simulation : tb/tb_lab3.v (Icarus / ModelSim) -> sim/tb_lab3.log : 38 checks, 0 errors, PASS
Report     : Lab3_Report.docx / .pdf  (fill in the yellow boxes and the Observed column at the board)
