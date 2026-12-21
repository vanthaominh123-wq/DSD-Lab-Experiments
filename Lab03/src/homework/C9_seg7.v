// C9 - BCD to 7-segment decoder for the DE2-115 HEX displays (segments are ACTIVE LOW: 0 = on)
`timescale 1ns/1ps
//      inputs A B C D (A = MSB), valid codes 0 - 9 (10 - 15 are don't-cares)
//      active-high minimized equations (book Example 3.10 derives segment a):
//      a = A + C + BD + B'D'        b = B' + C'D' + CD          c = B + C' + D
//      d = A + B'D' + B'C + CD' + BC'D                          e = B'D' + CD'
//      f = A + C'D' + BC' + BD'     g = A + B'C + BC' + CD'
//      hex[0] = segment a ... hex[6] = segment g ; hex[i] = NOT(segment)
module seg7_gl (input [3:0] bcd, output [6:0] hex);
  wire A = bcd[3], B = bcd[2], C = bcd[1], D = bcd[0];
  wire An, Bn, Cn, Dn;
  wire sa, sb, sc, sd, se, sf, sg;
  wire a1, a2, b1, b2, d1, d2, d3, d4, e1, e2, f1, f2, f3, g1, g2, g3;
  // inverters
  not  i1 (An, A);
  not  i2 (Bn, B);
  not  i3 (Cn, C);
  not  i4 (Dn, D);
  // product terms
  and  ia1 (a1, B, D);
  and  ia2 (a2, Bn, Dn);
  and  ib1 (b1, Cn, Dn);
  and  ib2 (b2, C, D);
  and  id1 (d1, Bn, Dn);
  and  id2 (d2, Bn, C);
  and  id3 (d3, C, Dn);
  and  id4 (d4, B, Cn, D);
  and  ie1 (e1, Bn, Dn);
  and  ie2 (e2, C, Dn);
  and  if1 (f1, Cn, Dn);
  and  if2 (f2, B, Cn);
  and  if3 (f3, B, Dn);
  and  ig1 (g1, Bn, C);
  and  ig2 (g2, B, Cn);
  and  ig3 (g3, C, Dn);
  // one OR per segment (active high)
  or   osa (sa, A, C, a1, a2);
  or   osb (sb, Bn, b1, b2);
  or   osc (sc, B, Cn, D);
  or   osd (sd, A, d1, d2, d3, d4);
  or   ose (se, e1, e2);
  or   osf (sf, A, f1, f2, f3);
  or   osg (sg, A, g1, g2, g3);
  // active-low outputs for the DE2-115
  not  na (hex[0], sa);
  not  nb (hex[1], sb);
  not  nc (hex[2], sc);
  not  nd (hex[3], sd);
  not  ne (hex[4], se);
  not  nf (hex[5], sf);
  not  ng (hex[6], sg);
endmodule
