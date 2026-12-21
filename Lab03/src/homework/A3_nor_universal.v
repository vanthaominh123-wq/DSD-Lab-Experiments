// A3 - NOR is also universal: NOT, OR, AND, NAND and XNOR built from 2-input NOR gates only
`timescale 1ns/1ps
module nor_universal (input a, b,
                      output y_not, y_or, y_and, y_nand, y_xnor);
  wire n_ab, nb, x1, x2;
  nor g1 (y_not,  a, a);          // NOT  = (a + a)'
  nor g2 (nb,     b, b);          // b'
  nor g3 (n_ab,   a, b);          // (a + b)' - shared by OR and XNOR
  nor g4 (y_or,   n_ab, n_ab);    // OR   = ((a + b)')'
  nor g5 (y_and,  y_not, nb);     // AND  = (a' + b')'
  nor g6 (y_nand, y_and, y_and);  // NAND = NOT(AND)
  nor g7 (x1,     a, n_ab);       // XNOR: 4 gates (dual of the NAND XOR)
  nor g8 (x2,     b, n_ab);
  nor g9 (y_xnor, x1, x2);
endmodule
