`timescale 1ns/1ps
// Testbench - Experiment 6 : 4:1 multiplexer, exhaustive (64 vectors), 4 models
module tb_ex6_mux41;
  reg  [3:0] in;
  reg  [1:0] s;
  wire y_df, y_gl, y_v1, y_v2;
  wire expected = in[s];
  integer i, errors = 0;

  mux41_df         dut_df (.i0(in[0]), .i1(in[1]), .i2(in[2]), .i3(in[3]), .s0(s[0]), .s1(s[1]), .y(y_df));
  mux41_structural dut_gl (.i0(in[0]), .i1(in[1]), .i2(in[2]), .i3(in[3]), .s0(s[0]), .s1(s[1]), .y(y_gl));
  mux41beh_v1      dut_v1 (.in(in), .s(s), .y(y_v1));
  mux41beh_v2      dut_v2 (.in(in), .s(s), .y(y_v2));

  initial begin
    $dumpfile("tb_ex6_mux41.vcd");
    $dumpvars(0, tb_ex6_mux41);
    $display("H,s1,s0,i3,i2,i1,i0,y");
    for (i = 0; i < 64; i = i + 1) begin
      {s, in} = i[5:0];
      #10;
      if (y_df !== expected || y_gl !== expected || y_v1 !== expected || y_v2 !== expected) begin
        errors = errors + 1;
        $display("ERROR s=%b in=%b DF=%b GL=%b IF=%b CASE=%b", s, in, y_df, y_gl, y_v1, y_v2);
      end
      $display("V,%0t,%b,%b,%b,%b,%b,%b,%b", $time, s[1], s[0], in[3], in[2], in[1], in[0], y_gl);
    end
    #10;
    $display("RESULT ex6 %s  vectors=64  errors=%0d", errors ? "FAIL" : "PASS", errors);
    $finish;
  end
endmodule
