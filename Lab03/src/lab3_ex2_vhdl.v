// ============================================================================
//  DSD Lab 3 - Experiment 2, VHDL version : same top level as lab3_ex2, but the
//  Moore machine is the VHDL entity seq1011_moore_vhd (mixed-language design).
//  Quartus revision: lab3_ex2_vhdl
// ============================================================================
`timescale 1ns/1ps
module lab3_ex2_vhdl (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
                      output [17:0] LEDR, output [8:0] LEDG,
                      output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3];
  wire step, held, z_moore, z_mealy;
  wire [2:0] st_moore;
  wire [1:0] st_mealy;
  reg  [7:0] history, hits;
  key_pulse         kp (.clk(clk), .rst_n(rst_n), .key_n(KEY[1]), .pulse(step), .pressed(held));
  seq1011_moore_vhd fm (.clk(clk), .rst_n(rst_n), .en(step), .x(SW[0]),
                        .z(z_moore), .state(st_moore));          // <-- VHDL instance
  seq1011_mealy     fy (.clk(clk), .rst_n(rst_n), .en(step), .x(SW[0]),
                        .z(z_mealy), .state(st_mealy));
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin history <= 8'd0; hits <= 8'd0; end
    else begin
      if (step)                    history <= {history[6:0], SW[0]};
      if (step && st_moore == 3'd3 && SW[0]) hits <= hits + 8'd1;
    end
  assign LEDR = {10'b0, history};
  assign LEDG = {7'b0, z_mealy, z_moore};
  hex7seg h0 (.hex({1'b0, st_moore}), .seg(HEX0));
  hex7seg h2 (.hex({2'b0, st_mealy}), .seg(HEX2));
  hex7seg h4 (.hex(hits[3:0]),        .seg(HEX4));
  hex7seg h5 (.hex(hits[7:4]),        .seg(HEX5));
  assign HEX1 = 7'h7F, HEX3 = 7'h7F, HEX6 = 7'h7F, HEX7 = 7'h7F;
endmodule
