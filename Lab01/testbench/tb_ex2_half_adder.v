`timescale 1ns/1ps
// Testbench - Experiment 2 : half adder, 3 models
module tb_ex2_half_adder;
  reg a, b;
  wire s_df, c_df, s_bh, c_bh, s_gl, c_gl;
  integer i, errors = 0;

  half_adder_dataflow   dut_df (.a(a), .b(b), .s(s_df), .Cout(c_df));
  half_adder_behavior   dut_bh (.sum(s_bh), .carry(c_bh), .a(a), .b(b));
  half_adder_structural dut_gl (.a(a), .b(b), .s(s_gl), .Cout(c_gl));

  initial begin
    $dumpfile("tb_ex2_half_adder.vcd");
    $dumpvars(0, tb_ex2_half_adder);
    $display("H,a,b,Cout,S");
    for (i = 0; i < 4; i = i + 1) begin
      {a, b} = i[1:0];
      #10;
      if ({c_df, s_df} !== a + b || {c_bh, s_bh} !== a + b || {c_gl, s_gl} !== a + b) begin
        errors = errors + 1;
        $display("ERROR a=%b b=%b DF=%b%b BH=%b%b GL=%b%b", a, b, c_df, s_df, c_bh, s_bh, c_gl, s_gl);
      end
      $display("V,%0t,%b,%b,%b,%b", $time, a, b, c_df, s_df);
    end
    #10;
    $display("RESULT ex2 %s  vectors=4  errors=%0d", errors ? "FAIL" : "PASS", errors);
    $finish;
  end
endmodule
