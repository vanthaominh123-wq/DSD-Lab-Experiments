DSD LAB 2 - DE2-115 (EP4CE115F29C7) - Quartus Prime Lite 20.1.1
=================================================================
1 project "lab2" (lab2.qpf), moi bai la 1 REVISION rieng, da compile san:
   output_files\lab2_ex1.sof ... lab2_ex6.sof, lab2_bonus_pwm.sof

NAP KIT NHANH NHAT: mo thu muc NAP_KIT, nhap dup file nap_lab2_exN.bat
NAP BANG QUARTUS : Tools > Programmer > USB-Blaster, JTAG > Add File...
                   chon output_files\lab2_exN.sof > Start (cong tac RUN/PROG = RUN)
DOI BAI TRONG QUARTUS: Project > Revisions... (hoac o chon revision tren thanh
                   cong cu) > chon lab2_exN > Set Current, roi Ctrl+L de compile.
MA SO SINH VIEN  : sua 4 so cuoi MSSV trong 3 file rtl\lab2_ex1.v, rtl\lab2_ex4.v,
                   rtl\lab2_ex6.v, dong  parameter [15:0] STUDENT_ID = 16'h1234
                   (vd MSSV 20201234 -> 16'h1234), roi compile lai 3 bai do.
                   Ban hien tai dang de 2097 (MSSV EEEEIU22097).

BAI 1  7-seg   : SW[15:0] -> HEX3..HEX0 (hex), HEX7..HEX4 = MSSV, SW17 = 1 tat HEX3..0
                 Test: 0x1234 -> 1 2 3 4 ; 0xABCD -> A b C d ; 0x0F96 -> 0 F 9 6
BAI 2  ALU     : A=SW3..0 (HEX6), B=SW7..4 (HEX4), op=SW10..8 (HEX2), Y=HEX0,
                 LEDG3..0 = N V C Z.  vd 7+1 -> Y=8, NVCZ=1100 ; 8-1 -> 7, 0110
BAI 3  latch/FF: KEY0 = clock tay, KEY1 = reset, SW0=d, SW1=g, SW2=en, SW17..10=data
                 LEDR0 latch, LEDR1 FF reset bat dong bo, LEDR2 FF reset dong bo,
                 HEX1-0 / LEDR17..10 = thanh ghi 8 bit
BAI 4  dong ho : SW0 = chay/dung, KEY0 = xoa, KEY3 = reset, SW17 = chay nhanh x100
                 HEX3-2 = phut, HEX1-0 = giay, HEX7-4 = MSSV, LEDG0 nhap nhay moi giay
BAI 5  Knight Rider + LFSR: SW1..0 toc do (2/5/10/20 Hz), SW2 = chay LFSR,
                 SW17..10 = seed (HEX5-4), KEY1 = nap seed, KEY3 = reset
                 LFSR tu 01: 01 02 04 08 11 23 47 8E 1C 38 71 E2 ...
BAI 6  dong ho dung bo dem VHDL: giong het bai 4
                 (Tools > Netlist Viewers > RTL Viewer: thay 4 khoi bcd_counter_vhd)
BONUS  PWM     : SW7..0 = do sang (duty), HEX1-0 = duty hex, HEX5-4 = % do sang

MO PHONG
  Icarus : cd sim ; iverilog -g2012 -s tb_lab2 -o sim ../rtl/lab2_ex[1-5].v ../tb/tb_lab2.v ; vvp sim
  ModelSim (thu muc sim): do modelsim_verilog.do   |   do modelsim_vhdl.do
