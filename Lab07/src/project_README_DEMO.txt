LAB 7 - PIPELINED MIPS TREN DE2-115 - HUONG DAN DEMO
====================================================
Mo project: shortcut "Lab7 Quartus (DE2-115)" tren Desktop (quartus\lab7.qpf).
Nap nhanh: thu muc NAP_KIT, double-click nap_<revision>.bat (can cam USB-Blaster).

REVISION
  ex00_tools    Lab 0  - kiem tra cong cu (lab_demos LAB 0)
  ex01_flops    Lab 1  - SW7-0 = d, SW8 = en, SW9 = clear, KEY1 = clock, KEY0 = reset -> HEX1-0, LEDR7-0
  ex02_mux      Lab 2  - a = SW3-0, b = SW7-4, s = SW9-8 -> HEX3-0 = {b, a, y}, LEDR9 = (a == b)
  ex03_alu      Lab 3  - a = SW3-0, b = SW7-4 (co dau), SW9-8 = add/sub/and/slt -> HEX3-0, LEDR9 = zero
  ex04_control  Lab 4  - SW3-0 = so lenh 0..9 (add sub and or slt lw sw beq addi j) -> LEDR9-0 = tin hieu dieu khien
  ex13_cpu      Lab 13 - CPU pipeline chay mipstest.asm
  ex13_t4       Lab 13 - CPU chay t4_program (mang: tong 50 -> Mem[0], max 25 -> Mem[4])
  ex12_bne      Lab 12 bai 3 - CPU co them lenh bne, chay bne_test.asm

DIEU KHIEN CPU (ex13_cpu, ex13_t4, ex12_bne)
  KEY0 = reset     KEY1 = STEP (moi lan nhan = 1 chu ky CPU)     SW9 = 1: chay tu dong ~3 Hz
  SW7-5 = sel: 000 PCF, 001 InstrD, 010 ALUOutM, 011 thanh ghi R[addr], 100 Mem[addr*4], 101 bo dem chu ky
  SW4-0 = addr     HEX7-HEX0 = gia tri 32 bit
  LEDR0 StallD  LEDR1 FlushE  LEDR2 FlushD  LEDR3 ForwardAD|BD   LEDR7 clock CPU  LEDR8 MemWrite  LEDR9 done
  LEDG1-0 ForwardAE  LEDG3-2 ForwardBE  LEDG7-5 = sel  LEDG8 = done

DEMO mipstest (ex13_cpu), step mode, SW9 = 0, sel = 000
  KEY0 reset, nhan KEY1 tung lan va so voi Table 13.3 trong report:
  nhan 7: StallD + FlushE (LEDR0, LEDR1), PCF giu 0000001C (branch stall)
  nhan 8: LEDR3 (forward vao Decode)
  nhan 11: FlushD (LEDR2) - beq nhay; nhan 18: FlushD - lenh j
  nhan 22: MemWrite (LEDR8); nhan 23: done (LEDR9, LEDG8)
  Sau do: sel 100, addr 10101 -> Mem[84] = 00000007; sel 011 addr 00111 -> $7 = 00000007
  Run mode: SW9 = 1, KEY0: bo dem chu ky (sel 101) tu dem, done sang sau 23 chu ky.

DEMO ex13_t4: SW9 = 1, KEY0, cho vai giay; sel 100 addr 00000 -> 00000032, addr 00001 -> 00000019
DEMO ex12_bne: SW9 = 1, KEY0; done sang o chu ky 41; sel 011 xem cac thanh ghi (xem report Lab 12)

MO PHONG LAI: (Git Bash, can iverilog + python) bash run_lab.sh all ; bash sim/run_extra.sh
