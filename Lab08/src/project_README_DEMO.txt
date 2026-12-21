LAB 8 - PIPELINED RISC-V PROCESSOR ON THE DE2-115  (Van Thao Minh, EEEEIU22097)
=================================================================================

1. Open the project: desktop shortcut "Lab8 Quartus (DE2-115)" (quartus/lab8.qpf).
   Choose the revision in the toolbar (ex17_cpu = processor with riscvtest).
2. Program the kit: double-click NAP_KIT\nap_ex17_cpu.bat (or Tools > Programmer > Start).
   Other revisions: nap_ex17_t3 (t3_branch), nap_ex18_ext (bne/jalr, t5_call),
   nap_ex00_tools, nap_ex01_flops, nap_ex02_extend, nap_ex03_alu, nap_ex05_control (Labs 0-5).

DE2-115 CONTROLS (ex17_cpu, ex17_t3, ex18_ext)
  KEY0 = reset          KEY1 = STEP (one press = one CPU clock)      SW9 = run (about 3 Hz)
  SW7-5 = sel           SW4-0 = register / memory word address
  HEX7-HEX0 = the whole 32-bit value
     sel 000 PCF   001 InstrD   010 ALUResultM   011 x[addr]
     sel 100 Mem[addr*4]   101 cycle counter   110 ResultW   111 WriteDataM
  LEDR0 = StallF/StallD   LEDR1 = FlushD   LEDR2 = FlushE
  LEDR7 = CPU clock   LEDR8 = MemWrite   LEDR9 = done
  LEDG1-0 = ForwardAE   LEDG3-2 = ForwardBE   LEDG7-5 = sel   LEDG8 = done

DEMO (riscvtest, all switches down = sel 000 shows PCF)
  KEY0              PCF = 00000000
  press 1, sel 001  InstrD = 00500113 (addi x2,x0,5)
  press 4           LEDG1-0 = 10 : ForwardAE from Memory (addi x7,x3,-9 needs x3)
  press 10          LEDR1 + LEDR2 : FlushD, FlushE (beq x4,x0,around taken)
  press 17          LEDR0 + LEDR2 + LEDR8 : load-use stall (lw x2 -> add x9) and the store
  press 20          LEDR1 + LEDR2 : flush after jal
  press 26          LEDR9 + LEDG8 : done
  then check        x2 = 00000019  (sel 011, addr 00010)
                    x9 = 00000012  (sel 011, addr 01001)
                    Mem[100] = 00000019  (sel 100, addr 11001)
                    Mem[96]  = 00000007  (sel 100, addr 11000)
  run mode          SW9 up: PCF loops 00000050, 00000054, 00000058; flush LEDs blink

LAB 0-5 DEMOS (top_de2_115_lab: SW9-0 inputs, HEX3-0 output, LEDR9-0)
  ex00_tools    SW = 0000001010 -> 000A
  ex01_flops    d = SW5-0, en = SW8, clear = SW9, KEY1 = STEP, KEY0 = reset
                d=03 en=1 -> 0303 ; d=05 en=0 -> 0503 ; clear=1 -> 0500 (flush wins)
  ex02_extend   SW5-2 = instruction 0..15, SW1-0 = ImmSrc ; 0111 + ImmSrc 00 -> FFE2
  ex03_alu      a = SW2-0, b = SW5-3 (signed), ALUControl = SW8-6, LEDR9 = zero
  ex05_control  SW3-0 = instruction 0..12, LEDR9-1 = control word, HEX0 = ALUControl

Report: Lab8_Report.docx / Lab8_Report.pdf (Observed columns and photos: fill in at the board).
