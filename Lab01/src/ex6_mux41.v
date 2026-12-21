// ============================================================================
// Lab 1 - Experiment 6 : 4-to-1 multiplexer
// Select convention used in ALL models:  {s1,s0} = 00 -> i0, 01 -> i1,
//                                                  10 -> i2, 11 -> i3
// ============================================================================

// ---------------------------------------------------------------- Gate level
module mux41_structural (i0, i1, i2, i3, s0, s1, y);
  input  i0, i1, i2, i3, s0, s1;
  output y;
  wire   n_s0, n_s1, a0, a1, a2, a3;

  not g0 (n_s0, s0);
  not g1 (n_s1, s1);
  and g2 (a0, i0, n_s1, n_s0);
  and g3 (a1, i1, n_s1, s0);
  and g4 (a2, i2, s1,   n_s0);
  and g5 (a3, i3, s1,   s0);
  or  g6 (y, a0, a1, a2, a3);
endmodule

// ---------------------------------------------------------------- Dataflow
module mux41_df (i0, i1, i2, i3, s0, s1, y);
  input  i0, i1, i2, i3, s0, s1;
  output y;
  assign y = (i0 & ~s1 & ~s0) | (i1 & ~s1 & s0) |
             (i2 &  s1 & ~s0) | (i3 &  s1 & s0);
endmodule

// ---------------------------------------------------------------- Behavioral v1 (if-else)
// Handout bug fixed: the handout mapped s=2'b10 -> in[1] and s=2'b01 -> in[2]
// (bits swapped), which disagrees with the other models. Fixed here.
module mux41beh_v1 (in, s, y);
  output y;
  input  [3:0] in;
  input  [1:0] s;
  reg    y;

  always @(in, s) begin
    if      (s[1] == 1'b0 && s[0] == 1'b0) y = in[0];
    else if (s[1] == 1'b0 && s[0] == 1'b1) y = in[1];
    else if (s[1] == 1'b1 && s[0] == 1'b0) y = in[2];
    else                                   y = in[3];
  end
endmodule

// ---------------------------------------------------------------- Behavioral v2 (case)
module mux41beh_v2 (in, s, y);
  output y;
  input  [3:0] in;
  input  [1:0] s;
  reg    y;

  always @(in, s) begin
    case ({s[1], s[0]})
      2'b00:   y = in[0];
      2'b01:   y = in[1];
      2'b10:   y = in[2];
      default: y = in[3];
    endcase
  end
endmodule
