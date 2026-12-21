`timescale 1ns/1ps
// Testbench - Experiment 1 : all logic gates, 3 models compared to expected values
module tb_ex1_allgates;
  reg a, b;
  wire [6:0] y_df, y_bh, y_gl;   // {and, or, not, nand, nor, xor, xnor}
  reg  [6:0] exp_y;
  integer i, errors = 0;

  allgate_DF dut_df (a, b, y_df[6], y_df[5], y_df[4], y_df[3], y_df[2], y_df[1], y_df[0]);
  allgate_BH dut_bh (a, b, y_bh[6], y_bh[5], y_bh[4], y_bh[3], y_bh[2], y_bh[1], y_bh[0]);
  allgate_GL dut_gl (a, b, y_gl[6], y_gl[5], y_gl[4], y_gl[3], y_gl[2], y_gl[1], y_gl[0]);

  initial begin
    $dumpfile("tb_ex1_allgates.vcd");
    $dumpvars(0, tb_ex1_allgates);
    $display("H,a,b,AND,OR,NOT,NAND,NOR,XOR,XNOR");
    for (i = 0; i < 4; i = i + 1) begin
      {a, b} = i[1:0];
      #10;
      exp_y = {a & b, a | b, ~a, ~(a & b), ~(a | b), a ^ b, ~(a ^ b)};
      if (y_df !== exp_y || y_bh !== exp_y || y_gl !== exp_y) begin
        errors = errors + 1;
        $display("ERROR a=%b b=%b DF=%b BH=%b GL=%b expected=%b", a, b, y_df, y_bh, y_gl, exp_y);
      end
      $display("V,%0t,%b,%b,%b,%b,%b,%b,%b,%b,%b", $time, a, b,
               y_df[6], y_df[5], y_df[4], y_df[3], y_df[2], y_df[1], y_df[0]);
    end
    #10;
    $display("RESULT ex1 %s  vectors=4  errors=%0d", errors ? "FAIL" : "PASS", errors);
    $finish;
  end
endmodule
