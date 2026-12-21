LAB 4 - DE2-115 DEMO GUIDE  (Van Thao Minh - EEEEIU22097)
==========================================================
Open    : Desktop "Lab4 Quartus (DE2-115)"  (quartus/lab4.qpf)
          Choose the revision lab4_e1 ... lab4_e10 in the toolbar (= Set as Top-Level lab4_eN_top).
Program : Desktop "Lab4 - Nap kit" -> double-click nap_lab4_eN.bat   (USB-Blaster [USB-0], switch on RUN)
Simulate: Git Bash in this folder:  sh sim/run_all.sh     (all lines PASS, logs in sim/out/)

E1  PC register      SW17-0 = value, KEY0 = load (once per press), KEY1 = reset, HEX7-0 = q, LEDG0 = KEY0 held
E2  adder            SW15-8 = a, SW7-0 = b (8-bit signed), HEX7-6 = a, HEX5-4 = b, HEX3-0 = sum low (SW17=0) / high (SW17=1)
E3  PC + 4           KEY0 = step, SW17 = 1 run (1 step/s), KEY1 = reset, HEX7-4 = pc, HEX3-0 = pc+4, LEDG0 toggles
E4  instr. memory    SW5-0 = word number, HEX7-0 = instruction (word 10 = 32320048 andi)
E5  fetch            as E3; HEX7-0 = instr (SW16=0) or pc (SW16=1), LEDR7-0 = pc[7:0]
E6  signext/sl2/mux  SW15-0 = immediate, SW17 = 0 SignImm / 1 SignImm<<2, HEX7-0 = result
E7  register file    SW17-13 = A, SW12-8 = B, SW7-0 = data, KEY0 = write R[A]; HEX7-4 = R[A], HEX3-0 = R[B]
E8  ALU              SW17-15 = ALUControl, SW13-7 = a, SW6-0 = b (7-bit signed), SW14 = show operands, LEDG0 = zero
E9  data memory      SW13-8 = word, SW7-0 = data, SW17 = write enable + KEY0 = write, HEX7-0 = ReadData
E10 regfile + ALU    SW17-15 = ALUControl, SW14-10 = rd, SW9-5 = rs, SW4-0 = rt
                     KEY0 = execute R[rd] = R[rs] op R[rt], KEY2 = load R[rd] = SW9-0
                     HEX7-4 = R[rd], HEX3-0 = ALU result (before KEY0), LEDG0 = zero
                     Table 18: li $t0 = 02020 (KEY2), li $t1 = 02437 (KEY2), add $s1 = 14509 (KEY0) -> 0057

Report : Lab4_Report.docx / .pdf  - fill in the Observed columns and the yellow photo boxes at the board.
Bonus  : quartus_bonus/ (sync-read dmem in M9K, CLA vs carry-chain adder), extra/ (zeroext, dmem_sync, adder_cla)
