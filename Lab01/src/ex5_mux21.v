// ============================================================================
// Lab 1 - Experiment 5 : 2-to-1 multiplexer   y = sel ? i1 : i0
// ============================================================================

// ---------------------------------------------------------------- Dataflow
module mux21_data_flow (i0, i1, sel, y);
  input  i0, i1, sel;
  output y;
  assign y = (i0 & ~sel) | (i1 & sel);
endmodule

// ---------------------------------------------------------------- Behavioral
module mux21_behavioural (i0, i1, sel, y);
  input  i0, i1, sel;
  output y;
  reg    y;

  always @(*) begin
    if (sel == 1'b0) y = i0;
    else             y = i1;   // else-branch: no latch when sel is X/Z
  end
endmodule

// ---------------------------------------------------------------- Gate level
module mux21_structural (i0, i1, sel, y);
  input  i0, i1, sel;
  output y;
  wire   net1, net2, net3;

  not g1 (net1, sel);
  and g2 (net2, i1, sel);
  and g3 (net3, i0, net1);
  or  g4 (y,    net3, net2);
endmodule
