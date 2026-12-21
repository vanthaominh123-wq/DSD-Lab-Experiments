// B7 - 4-bit carry-lookahead adder (book Section 4.2), two-level carry logic
`timescale 1ns/1ps
//      g_i = a_i b_i, p_i = a_i ^ b_i, s_i = p_i ^ c_i
//      c1 = g0 + p0 c0
//      c2 = g1 + p1 g0 + p1 p0 c0
//      c3 = g2 + p2 g1 + p2 p1 g0 + p2 p1 p0 c0
//      c4 = g3 + p3 g2 + p3 p2 g1 + p3 p2 p1 g0 + p3 p2 p1 p0 c0
module cla4_gl (input [3:0] a, b, input c0, output [3:0] s, output c4);
  wire [3:0] g, p;
  wire c1, c2, c3;
  wire t10, t20, t21, t30, t31, t32, t40, t41, t42, t43;
  // generate and propagate
  and ug0 (g[0], a[0], b[0]);  xor up0 (p[0], a[0], b[0]);
  and ug1 (g[1], a[1], b[1]);  xor up1 (p[1], a[1], b[1]);
  and ug2 (g[2], a[2], b[2]);  xor up2 (p[2], a[2], b[2]);
  and ug3 (g[3], a[3], b[3]);  xor up3 (p[3], a[3], b[3]);
  // carry c1
  and ua10 (t10, p[0], c0);
  or  uc1  (c1, g[0], t10);
  // carry c2
  and ua21 (t21, p[1], g[0]);
  and ua20 (t20, p[1], p[0], c0);
  or  uc2  (c2, g[1], t21, t20);
  // carry c3
  and ua32 (t32, p[2], g[1]);
  and ua31 (t31, p[2], p[1], g[0]);
  and ua30 (t30, p[2], p[1], p[0], c0);
  or  uc3  (c3, g[2], t32, t31, t30);
  // carry c4
  and ua43 (t43, p[3], g[2]);
  and ua42 (t42, p[3], p[2], g[1]);
  and ua41 (t41, p[3], p[2], p[1], g[0]);
  and ua40 (t40, p[3], p[2], p[1], p[0], c0);
  or  uc4  (c4, g[3], t43, t42, t41, t40);
  // sum bits
  xor us0 (s[0], p[0], c0);
  xor us1 (s[1], p[1], c1);
  xor us2 (s[2], p[2], c2);
  xor us3 (s[3], p[3], c3);
endmodule
