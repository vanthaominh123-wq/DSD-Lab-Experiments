// top_de2_115_lab: Labs 0-4 on the DE2-115 - set LAB with the Quartus parameter (set_parameter -name LAB n)
//   ported from top_de10lite_lab.v: SW[9:0] = inputs, LEDR[9:0] = outputs, HEX3..HEX0 = hex,
//   KEY[0] = reset, KEY[1] = step (active low, debounced here); HEX7..HEX4 are switched off
module top_de2_115_lab #(parameter LAB = 0)
                       (input         CLOCK_50,
                        input  [1:0]  KEY,
                        /* verilator lint_off UNUSEDSIGNAL */
                        input  [17:0] SW,             // SW[17:10] not used
                        /* verilator lint_on UNUSEDSIGNAL */
                        output [17:0] LEDR,
                        output [6:0]  HEX0, HEX1, HEX2, HEX3,
                        output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire        rst, step;
  wire [15:0] hex;
  debounce #(19) d1 (CLOCK_50, ~KEY[0], rst);       // 2^19 / 50 MHz = 10.5 ms
  debounce #(19) d2 (CLOCK_50, ~KEY[1], step);
  lab_demos #(LAB) demo (CLOCK_50, rst, step, SW[9:0], LEDR[9:0], hex);
  assign LEDR[17:10] = 8'b0;
  hex7seg h0 (hex[3:0],   HEX0);
  hex7seg h1 (hex[7:4],   HEX1);
  hex7seg h2 (hex[11:8],  HEX2);
  hex7seg h3 (hex[15:12], HEX3);
  assign HEX4 = 7'h7F;                              // active low: all segments off
  assign HEX5 = 7'h7F;
  assign HEX6 = 7'h7F;
  assign HEX7 = 7'h7F;
endmodule
