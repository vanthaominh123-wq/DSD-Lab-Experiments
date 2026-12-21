LAB 6 - MULTICYCLE MIPS ON THE DE2-115  (Van Thao Minh, EEEEIU22097)
=====================================================================

Desktop shortcuts
  Lab6 Quartus (DE2-115)  -> opens quartus/lab6.qpf (choose the revision in the toolbar box)
  Lab6 - Nap kit          -> NAP_KIT\nap_<revision>.bat : double-click = program the board
  Lab6_DE2_115            -> this folder (Lab6_Report.docx / .pdf = the report)

Revisions (all compiled, .sof in quartus/output_files)
  ex00_tools    Lab Ex. 0   SW9-0 -> LEDR9-0, HEX3-0 = SW as a hex number
  ex01_mux4     Lab Ex. 1   d0..d3 = SW1-0, SW3-2, SW5-4, SW7-6, s = SW9-8 -> LEDR1-0, HEX0
  ex02_flopenr  Lab Ex. 2   d = SW7-0, en = SW8, KEY1 = clock, KEY0 = reset -> LEDR7-0, HEX1-0
  ex03_alu      Lab Ex. 3   a = SW3-0, b = SW7-4, SW9-8: 00 add 01 sub 10 or 11 slt; HEX3-0 result, LEDR9 Zero
  ex04_regfile  Lab Ex. 4   addr = SW4-0, data = SW9-5, KEY1 writes; HEX shows R[addr]
  ex05_mem      Lab Ex. 5   word = SW5-0, SW9 = upper half; HEX shows Mem[word]
  ex09_fsm      Lab Ex. 9   op = SW5-0 (lw 100011, beq 000100, j 000010), KEY1 = clock, KEY0 = reset
                            HEX3 = state, HEX2-0 = {IorD M2R RDst SrcB PCSrc ALUOp}, LEDR9-4 = PCWr MemWr IRWr RegWr SrcA Br
  ex11_cpu      Lab Ex. 11  multicycle CPU, typical program (prog/fpga)
  ex11_memtest  Lab Ex. 11  same CPU, program prog/memtest
  ex12_ori      Lab Ex. 12  CPU extended with ori, program ext_ori/ori_test.asm
  ex11_ce       Lab Ex. 11 advanced: same CPU on CLOCK_50 with a clock enable (ext_ce/), same controls as ex11_cpu

CPU controls (ex11_cpu, ex11_memtest, ex12_ori, ex11_ce)
  KEY0 reset, KEY1 step (one press = one CPU clock), SW9 = 1 run (about 3 Hz)
  SW7-5 sel: 000 PC  001 IR  010 ALUOut  011 R[addr]  100 Mem[addr*4]  101 cycles  110 Adr  111 WriteData
  SW4-0 addr, HEX7-0 = 32-bit value, LEDR3-0 state, LEDR7 CPU clock, LEDR8 MemWrite, LEDR9 done (7 written to 84)

Demo 1 - step mode (ex11_cpu): SW9 = 0, SW7-5 = 000; KEY0, then press KEY1:
  S1 PC 4 -> S9 -> S10 -> S0 ; SW7-5 = 011, SW4-0 = 00010 -> R[2] = 5   (table Test 1)
Demo 2 - run mode (ex11_cpu): KEY0, SW9 = 1; after ~21 s LEDR9 (done) on, then
  R[2] = R[7] = 7, R[5] = B, Mem[80] = Mem[84] = 7 (addr 10100 / 10101). The cycle counter (101) is 0x3E = 62
  at the moment done lights, then keeps counting in the halt loop (watch it with SW7-5 = 101 while running)
Demo 3 - memtest (ex11_memtest): run -> Mem[80] = C, Mem[84] = 7, Mem[88] = 5, done after 34 cycles
Demo 4 - ori (ex12_ori): run -> R[3] = 0000FFFF (zero-extended!), R[5] = 00008000, R[9] = 5F,
  Mem[80] = 0000FFFF, Mem[84] = 7, done after 51 cycles; in step mode an ori goes S0 S1 S12(C) S13(D)

Simulation (Git Bash, Icarus Verilog on PATH)
  ./run_lab.sh all          19 testbenches of the code pack, all PASS (sim/run_all.out)
  sh sim/run_extra.sh       own board-table testbenches, exercises, Lab 12 flow (sim/run_extra.out)
