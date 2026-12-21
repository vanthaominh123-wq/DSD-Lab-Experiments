// top_de2_115_prog: own addition = top_de2_115 (Lab 11) with the program file as a
//   parameter, so that one Quartus project can hold several programs/processors:
//   MEMFILE = fpga.dat (typical program), memtest.dat (Lab 11 ex. 2), ori.dat (Lab 12)
//   Controls are the same as top_de2_115: KEY[0] = reset, KEY[1] = step, SW[9] = run,
//   SW[7:5] = sel, SW[4:0] = addr; LEDR[3:0] = state, LEDR[7] = CPU clock,
//   LEDR[8] = MemWrite, LEDR[9] = done. HEX7..HEX0 show the 32-bit value.
module top_de2_115_prog #(parameter MEMFILE = "fpga.dat")
                   (input         CLOCK_50,
                    input  [1:0]  KEY,
                    /* verilator lint_off UNUSEDSIGNAL */
                    input  [17:0] SW,
                    /* verilator lint_on UNUSEDSIGNAL */
                    output [17:0] LEDR,
                    output [6:0]  HEX0, HEX1, HEX2, HEX3,
                    output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire [31:0] value;
  wire [3:0]  state;
  wire        mw, done, cclk;
  cpu_board #(.DIV(23), .DB(19), .MEMFILE(MEMFILE)) board (CLOCK_50, ~KEY[0], ~KEY[1], SW[9],
                                        SW[7:5], SW[4:0],
                                        value, state, mw, done, cclk);
  hex7seg h0 (value[3:0],   HEX0);
  hex7seg h1 (value[7:4],   HEX1);
  hex7seg h2 (value[11:8],  HEX2);
  hex7seg h3 (value[15:12], HEX3);
  hex7seg h4 (value[19:16], HEX4);
  hex7seg h5 (value[23:20], HEX5);
  hex7seg h6 (value[27:24], HEX6);
  hex7seg h7 (value[31:28], HEX7);
  assign LEDR = {8'b0, done, mw, cclk, 3'b0, state};
endmodule
