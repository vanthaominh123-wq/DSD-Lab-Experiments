// A2 - NAND is a universal gate: NOT, AND, OR, NOR and XOR built from 2-input NAND gates only
`timescale 1ns/1ps
module nand_universal (input a, b,
                       output y_not, y_and, y_or, y_nor, y_xor);
  wire n_ab, nb, x1, x2;
  nand g1 (y_not, a, a);          // NOT  = (a a)'              1 gate
  nand g2 (nb,    b, b);          // b'
  nand g3 (n_ab,  a, b);          // (ab)'  - shared by AND and XOR
  nand g4 (y_and, n_ab, n_ab);    // AND  = ((ab)')'            2 gates
  nand g5 (y_or,  y_not, nb);     // OR   = (a' b')'            3 gates
  nand g6 (y_nor, y_or, y_or);    // NOR  = NOT(OR)             4 gates
  nand g7 (x1,    a, n_ab);       // XOR: 4 gates (g3, g7, g8, g9)
  nand g8 (x2,    b, n_ab);
  nand g9 (y_xor, x1, x2);
endmodule
