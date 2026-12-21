DSD LAB 1 - DE2-115 (EP4CE115F29C7) - Quartus Prime Lite 20.1.1
=================================================================
Mo project : Quartus > File > Open Project > Lab1.qpf
Compile    : Processing > Start Compilation (Ctrl+L)
Nap kit    : Tools > Programmer > Hardware Setup = USB-Blaster > Mode JTAG
             > tick output_files/Lab1.sof > Start   (cong tac RUN/PROG tren kit de o RUN)
LUU Y: dat project o duong dan NGAN (vd D:\Lab1_DE2_115). Duong dan qua dai
       Quartus se bao "Internal Error: Sub-system: FIO".

DIEU KHIEN TREN KIT (1 file .sof chua ca 7 bai, khong can nap lai)
  KEY0 = sang bai tiep theo (E1..E7)       HEX7 HEX6 = "E1".."E7"
  KEY1 = doi kieu model                    HEX5 HEX4 = dF / bH / GL / CA / IF
         dF=Dataflow  bH=Behavioral  GL=Gate level  CA=Behavioral case  IF=Behavioral if-else
  KEY2 = (chi bai 7) tang select S 0..15   HEX1 HEX0 = S
  KEY3 = reset ve E1 - dF
  LEDR17..0 luon bao trang thai SW17..0

  E1 all gates : a=SW1 b=SW0          -> LEDG6..0 = AND OR NOT NAND NOR XOR XNOR
  E2 half add  : a=SW1 b=SW0          -> LEDG1=Cout LEDG0=S, HEX0 = a+b
  E3 full add  : a=SW2 b=SW1 cin=SW0  -> LEDG1=Cout LEDG0=S, HEX0 = a+b+cin
  E4 4-bit RCA : A=SW7..4 B=SW3..0 Cin=SW8 -> LEDG4=Cout LEDG3..0=Sum
                 HEX3=A HEX2=B HEX1HEX0 = ket qua (hex)
  E5 mux 2:1   : i0=SW0 i1=SW1 sel=SW17          -> LEDG0=y, HEX0=sel
  E6 mux 4:1   : i0..i3=SW0..SW3 s1=SW17 s0=SW16 -> LEDG0=y, HEX0=select
  E7 mux 16:1  : in0..in15=SW0..SW15, S doi bang KEY2 -> LEDG0=y, HEX1HEX0=S

KICH BAN DEMO GOI Y
  E1: SW1=1,SW0=0 -> LEDG = 0101010 (OR, NAND, XOR sang). Bam KEY1 doi model, ket qua giu nguyen.
  E3: bat 3 SW (1+1+1) -> HEX0 = 3, LEDG1 va LEDG0 sang. Bam KEY1 qua 5 model.
  E4: A=9 (SW7..4=1001), B=8 (SW3..0=1000), Cin=1 -> HEX1HEX0 = 12 (hex) = 18.
  E7: chi bat SW11 -> bam KEY2 den S=11 thi LEDG0 sang.

MO PHONG
  Icarus : cd sim ; sh run_all_iverilog.sh
  ModelSim: trong thu muc sim:  do modelsim_run.do tb_ex3_full_adder
