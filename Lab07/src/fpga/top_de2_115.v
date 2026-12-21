// top_de2_115: Lab 13 top level for the Terasic DE2-115 (Cyclone IV E EP4CE115F29C7, 50 MHz)
//   ported from top_de10lite.v; the switches, keys and LEDR[9:0] keep the DE10-Lite meaning
//   KEY[0] = reset, KEY[1] = step (keys are ACTIVE LOW), SW[9] = run,
//   SW[7:5] = sel, SW[4:0] = addr
//   HEX7..HEX0 = all 32 bits of the selected value (the DE2-115 has 8 digits, so SW[8] is not needed)
//   LEDR[0] = StallD, LEDR[1] = FlushE, LEDR[2] = FlushD, LEDR[3] = ForwardAD|ForwardBD,
//   LEDR[7] = CPU clock, LEDR[8] = MemWrite, LEDR[9] = done
//   LEDG[1:0] = ForwardAE, LEDG[3:2] = ForwardBE (were HEX4 on the DE10-Lite), LEDG[7:5] = sel, LEDG[8] = done
module top_de2_115 #(parameter DIV = 23, parameter DB = 19, parameter MEMFILE = "mipstest.hex")
                   (input         CLOCK_50,
                    input  [1:0]  KEY,            // push buttons, active low
                    /* verilator lint_off UNUSEDSIGNAL */
                    input  [17:0] SW,             // SW[17:10] and SW[8] not used
                    /* verilator lint_on UNUSEDSIGNAL */
                    output [17:0] LEDR,
                    output [8:0]  LEDG,
                    output [6:0]  HEX0, HEX1, HEX2, HEX3,
                    output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire [31:0] value;
  wire [7:0]  hz;                                 // {FwdAD|FwdBD, ForwardBE, ForwardAE, FlushD, FlushE, StallD}
  wire        mw, done, cclk;
  cpu_board #(.DIV(DIV), .DB(DB), .MEMFILE(MEMFILE)) board (CLOCK_50, ~KEY[0], ~KEY[1], SW[9], SW[7:5], SW[4:0],
                                                            value, hz, mw, done, cclk);
  hex7seg h0 (value[3:0],   HEX0);
  hex7seg h1 (value[7:4],   HEX1);
  hex7seg h2 (value[11:8],  HEX2);
  hex7seg h3 (value[15:12], HEX3);
  hex7seg h4 (value[19:16], HEX4);
  hex7seg h5 (value[23:20], HEX5);
  hex7seg h6 (value[27:24], HEX6);
  hex7seg h7 (value[31:28], HEX7);
  assign LEDR = {8'b0, done, mw, cclk, 3'b0, hz[7], hz[2:0]};
  assign LEDG = {done, SW[7:5], 1'b0, hz[6:5], hz[4:3]};
endmodule
