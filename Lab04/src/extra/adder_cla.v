`timescale 1ns/1ps
// adder (carry-lookahead version): eight 4-bit CLA blocks with a ripple between the blocks
//   additional exercise 4 - same ports as rtl/adder.v - Van Thao Minh, EEEEIU22097
module cla4 (input [3:0] a, b, input cin, output [3:0] s, output cout);
  wire [3:0] g = a & b, p = a ^ b;
  wire c1 = g[0] | (p[0] & cin);
  wire c2 = g[1] | (p[1] & g[0]) | (p[1] & p[0] & cin);
  wire c3 = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & cin);
  assign cout = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]) | (p[3] & p[2] & p[1] & p[0] & cin);
  assign s = p ^ {c3, c2, c1, cin};
endmodule
module adder (input  [31:0] a, b,
              output [31:0] y);
  wire [8:0] c;
  assign c[0] = 1'b0;
  genvar i;
  generate
    for (i = 0; i < 8; i = i + 1) begin : blk
      cla4 u (.a(a[4*i +: 4]), .b(b[4*i +: 4]), .cin(c[i]), .s(y[4*i +: 4]), .cout(c[i+1]));
    end
  endgenerate
endmodule
