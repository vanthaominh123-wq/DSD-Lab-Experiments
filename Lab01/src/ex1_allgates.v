// ============================================================================
// Lab 1 - Experiment 1 : All basic logic gates (AND, OR, NOT, NAND, NOR, XOR, XNOR)
// Three modelling styles: Dataflow / Behavioral / Gate-level (structural)
// ============================================================================

// ---------------------------------------------------------------- Dataflow
module allgate_DF (a, b, yand, yor, ynot, ynand, ynor, yxor, yxnor);
  input  a, b;
  output yand, yor, ynot, ynand, ynor, yxor, yxnor;

  assign yand  =  a & b;      // AND
  assign yor   =  a | b;      // OR
  assign ynot  = ~a;          // NOT
  assign ynand = ~(a & b);    // NAND
  assign ynor  = ~(a | b);    // NOR
  assign yxor  =  a ^ b;      // XOR
  assign yxnor = ~(a ^ b);    // XNOR
endmodule

// ---------------------------------------------------------------- Behavioral
// Note: the handout put "assign" statements inside the always block
// (procedural continuous assignment). That is not synthesizable style, so
// plain blocking assignments are used here.
module allgate_BH (a, b, yand, yor, ynot, ynand, ynor, yxor, yxnor);
  input  a, b;
  output yand, yor, ynot, ynand, ynor, yxor, yxnor;
  reg    yand, yor, ynot, ynand, ynor, yxor, yxnor;

  always @(*) begin
    yand  =  a & b;
    yor   =  a | b;
    ynot  = ~a;
    ynand = ~(a & b);
    ynor  = ~(a | b);
    yxor  =  a ^ b;
    yxnor = ~(a ^ b);
  end
endmodule

// ---------------------------------------------------------------- Gate level
module allgate_GL (a, b, yand, yor, ynot, ynand, ynor, yxor, yxnor);
  input  a, b;
  output yand, yor, ynot, ynand, ynor, yxor, yxnor;

  and  G1 (yand,  a, b);
  or   G2 (yor,   a, b);
  not  G3 (ynot,  a);
  nand G4 (ynand, a, b);
  nor  G5 (ynor,  a, b);
  xor  G6 (yxor,  a, b);
  xnor G7 (yxnor, a, b);
endmodule
