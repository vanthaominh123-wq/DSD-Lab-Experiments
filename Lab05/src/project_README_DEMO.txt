LAB 5 - SINGLE-CYCLE MIPS ON THE DE2-115 - DEMO GUIDE  (Van Thao Minh - EEEEIU22097)
====================================================================================
Open    : Desktop "Lab5 Quartus (DE2-115)"  (quartus/lab5.qpf). Revisions in the toolbar:
            lab5_main  = processor of Exp. 1-5   (SW12: 0 memfile, 1 fib)
            lab5_exp6  = Exp. 6, + bne, ori      (SW12: 0 memfile, 1 test_ext)
            lab5_bonus = + andi slti lui jal jr  (SW12: 0 memfile, 1 bonus)
Program : Desktop "Lab5 - Nap kit" -> nap_lab5_main.bat / nap_lab5_exp6.bat / nap_lab5_bonus.bat
Simulate: Git Bash in this folder:  sh sim/run_all.sh     (every line PASS; logs in sim/out/)

Controls (board/lab8_top.v)
  KEY0  STEP one instruction (SW17 = 0)        KEY1  RESET (PC = 0, count = 0, PASS off)
  SW17  run mode, SW16 = 0: 2 instr/s, 1: 50 instr/s
  SW12  program 0 / 1 (taken at reset: press KEY1 after changing it)
  SW15-13 display: 000 PC  001 instr  010 ALU result  011 WriteData  100 R[SW4-0]
                   101 mem word SW10-5  110 instruction count  111 ReadData
  LEDR8-0 = PCSrc Zero Jump Branch MemtoReg MemWrite ALUSrc RegDst RegWrite, LEDR11-9 = ALUControl
  LEDG0 PASS (7 written to address 84), LEDG1 MemWrite, LEDG2 RegWrite, LEDG7 halted (j end), LEDG8 blinks

Demo 1 (lab5_main): SW12=0, SW17=0, SW15-13=001, KEY1, step with KEY0 -> LEDs as Table 22 of the report.
        After 16 steps LEDG0 on; SW15-13=101, SW10-5=010101 (word 21) -> 00000007.
Demo 2 (lab5_main): SW12=1, KEY1, SW17=1 -> LEDG7 lights; SW15-13=101, SW10-5=001111 -> 00000262;
        SW15-13=100, SW4-0=10000 -> 000003DB.
Demo 3 (lab5_exp6): SW12=1, KEY1, run -> word 21 = 0000000F, word 22 = 000080F1.
Demo 4 (lab5_bonus): SW12=1, KEY1, run -> R[16] = 12345678 (lui + ori), word 0 = F, word 1 = 37.

Report : Lab5_Report.docx / .pdf - fill in the Observed columns and the yellow photo boxes at the board.
