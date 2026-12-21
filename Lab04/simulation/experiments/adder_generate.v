`timescale 1ns/1ps
// adder (generate version): 32 full adders in a ripple chain - question 3 of Experiment 2
module full_adder (input a, b, cin, output s, cout);
  assign s    = a ^ b ^ cin;
  assign cout = (a & b) | (cin & (a ^ b));
endmodule
module adder (input  [31:0] a, b,
              output [31:0] y);
  wire [32:0] c;
  assign c[0] = 1'b0;
  genvar i;
  generate
    for (i = 0; i < 32; i = i + 1) begin : fa
      full_adder u (.a(a[i]), .b(b[i]), .cin(c[i]), .s(y[i]), .cout(c[i+1]));
    end
  endgenerate                                   // c[32] (carry out) is not used
endmodule
