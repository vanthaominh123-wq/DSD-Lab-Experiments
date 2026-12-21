`timescale 1ns/1ps
// Testbench - Experiment 3 : full adder, 5 models (DF, BH, BH-case, BH-if, gate level)
module tb_ex3_full_adder;
  reg a, b, cin;
  wire [1:0] y_df, y_bh, y_ca, y_if, y_gl;   // {Cout, S}
  wire [1:0] expected = a + b + cin;
  integer i, errors = 0;

  full_adder_DF   dut_df (.a(a), .b(b), .cin(cin), .S(y_df[0]), .Cout(y_df[1]));
  full_adder_BH   dut_bh (.a(a), .b(b), .c(cin), .sum(y_bh[0]), .carry(y_bh[1]));
  full_adder_BH1  dut_ca (.A(a), .B(b), .Cin(cin), .S(y_ca[0]), .Cout(y_ca[1]));
  full_adder_IF   dut_if (.A(a), .B(b), .Cin(cin), .S(y_if[0]), .Cout(y_if[1]));
  full_adder_STRU dut_gl (.A(a), .B(b), .Cin(cin), .Sum(y_gl[0]), .Carry(y_gl[1]));

  initial begin
    $dumpfile("tb_ex3_full_adder.vcd");
    $dumpvars(0, tb_ex3_full_adder);
    $display("H,a,b,cin,Cout,S");
    for (i = 0; i < 8; i = i + 1) begin
      {a, b, cin} = i[2:0];
      #10;
      if (y_df !== expected || y_bh !== expected || y_ca !== expected ||
          y_if !== expected || y_gl !== expected) begin
        errors = errors + 1;
        $display("ERROR abc=%b%b%b DF=%b BH=%b CASE=%b IF=%b GL=%b exp=%b",
                 a, b, cin, y_df, y_bh, y_ca, y_if, y_gl, expected);
      end
      $display("V,%0t,%b,%b,%b,%b,%b", $time, a, b, cin, y_df[1], y_df[0]);
    end
    #10;
    $display("RESULT ex3 %s  vectors=8  errors=%0d", errors ? "FAIL" : "PASS", errors);
    $finish;
  end
endmodule
