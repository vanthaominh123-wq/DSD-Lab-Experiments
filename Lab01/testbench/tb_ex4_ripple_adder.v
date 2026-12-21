`timescale 1ns/1ps
// Testbench - Experiment 4 : 4-bit ripple carry adder, exhaustive (512 vectors), 3 models
module tb_ex4_ripple_adder;
  reg  [3:0] A, B;
  reg        Cin;
  wire [4:0] y_df, y_bh, y_gl;   // {Cout, Sum}
  wire [4:0] expected = A + B + Cin;
  integer i, errors = 0;

  Four_bit_Adder_DF   dut_df (.A(A), .B(B), .Cin(Cin), .Sum(y_df[3:0]), .Cout(y_df[4]));
  Four_bit_Adder_BH   dut_bh (.A(A), .B(B), .Cin(Cin), .Sum(y_bh[3:0]), .Cout(y_bh[4]));
  four_bit_adder_STRU dut_gl (.cin(Cin), .a(A), .b(B), .s(y_gl[3:0]), .cout(y_gl[4]));

  initial begin
    $dumpfile("tb_ex4_ripple_adder.vcd");
    $dumpvars(0, tb_ex4_ripple_adder);
    $display("H,A,B,Cin,Cout,Sum");
    for (i = 0; i < 512; i = i + 1) begin
      {Cin, A, B} = i[8:0];
      #10;
      if (y_df !== expected || y_bh !== expected || y_gl !== expected) begin
        errors = errors + 1;
        $display("ERROR A=%0d B=%0d Cin=%b DF=%0d BH=%0d GL=%0d exp=%0d",
                 A, B, Cin, y_df, y_bh, y_gl, expected);
      end
      $display("V,%0t,%0d,%0d,%b,%b,%0d", $time, A, B, Cin, y_gl[4], y_gl[3:0]);
    end
    #10;
    $display("RESULT ex4 %s  vectors=512  errors=%0d", errors ? "FAIL" : "PASS", errors);
    $finish;
  end
endmodule
