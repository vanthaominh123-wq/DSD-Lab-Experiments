`timescale 1ns/1ps
// top_de2_115: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7, 50 MHz) top level of Lab Exercise 17
//   (own port of fpga/top_de10lite.v, LAB17 part; Lab 8 report)
//   KEY0 reset, KEY1 step (the keys are active low), SW9 run (slow clock), SW7..5 sel, SW4..0 addr
//   HEX7..HEX0 = the whole 32-bit value (no "upper half" switch needed)
//   LEDR0 StallF/StallD, LEDR1 FlushD, LEDR2 FlushE, LEDR7 CPU clock, LEDR8 MemWrite, LEDR9 done
//   LEDG1..0 = ForwardAE, LEDG3..2 = ForwardBE, LEDG7..5 = sel, LEDG8 = done
module top_de2_115 #(parameter DIV = 23, parameter DB = 19, parameter MEMFILE = "riscvtest64.txt")
                    (input         CLOCK_50,
                     input  [3:0]  KEY,
                     input  [17:0] SW,
                     output [17:0] LEDR,
                     output [8:0]  LEDG,
                     output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [31:0] value;
  wire [6:0]  hz;                       // {ForwardAE, ForwardBE, FlushE, FlushD, StallD}
  wire        mw, done, cclk;

  cpu_board #(.DIV(DIV), .DB(DB), .MEMFILE(MEMFILE))
    board (CLOCK_50, ~KEY[0], ~KEY[1], SW[9], SW[7:5], SW[4:0], value, hz, mw, done, cclk);

  hex7seg h0 (value[3:0],   HEX0);  hex7seg h1 (value[7:4],   HEX1);
  hex7seg h2 (value[11:8],  HEX2);  hex7seg h3 (value[15:12], HEX3);
  hex7seg h4 (value[19:16], HEX4);  hex7seg h5 (value[23:20], HEX5);
  hex7seg h6 (value[27:24], HEX6);  hex7seg h7 (value[31:28], HEX7);

  assign LEDR = {8'b0, done, mw, cclk, 4'b0, hz[2], hz[1], hz[0]};
  assign LEDG = {done, SW[7:5], 1'b0, hz[4:3], hz[6:5]};
endmodule
