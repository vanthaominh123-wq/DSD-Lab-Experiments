// ============================================================================
// Lab 1 - Experiment 7 : 16-to-1 multiplexer, structural, built from FIVE
// 4-to-1 multiplexers (4 in the first level, 1 in the second level).
//
//   in[3:0]   --> M0 --\
//   in[7:4]   --> M1 ---\        s[1:0] selects inside each first-level mux
//   in[11:8]  --> M2 ---/ M4 --> y   s[3:2] selects in the second-level mux
//   in[15:12] --> M3 --/
//
// Parameter MODEL picks which 4:1 mux implementation is used as building block
//   0 = mux41_df (dataflow)      2 = mux41_structural (gate level)
//   3 = mux41beh_v2 (case)       4 = mux41beh_v1 (if-else)
// ============================================================================

// Wrapper: one common port list for the four 4:1 mux implementations
module mux41_any #(parameter MODEL = 2) (input [3:0] in, input [1:0] s, output y);
  generate
    if (MODEL == 0) begin : g_df
      mux41_df         u (.i0(in[0]), .i1(in[1]), .i2(in[2]), .i3(in[3]),
                          .s0(s[0]), .s1(s[1]), .y(y));
    end else if (MODEL == 3) begin : g_case
      mux41beh_v2      u (.in(in), .s(s), .y(y));
    end else if (MODEL == 4) begin : g_if
      mux41beh_v1      u (.in(in), .s(s), .y(y));
    end else begin : g_gl
      mux41_structural u (.i0(in[0]), .i1(in[1]), .i2(in[2]), .i3(in[3]),
                          .s0(s[0]), .s1(s[1]), .y(y));
    end
  endgenerate
endmodule

// ---------------------------------------------------------------- 16:1 structural
module mux161_structural #(parameter MODEL = 2) (in, s, y);
  input  [15:0] in;
  input  [3:0]  s;
  output        y;
  wire   [3:0]  w;     // outputs of the first level

  mux41_any #(MODEL) M0 (.in(in[3:0]),   .s(s[1:0]), .y(w[0]));
  mux41_any #(MODEL) M1 (.in(in[7:4]),   .s(s[1:0]), .y(w[1]));
  mux41_any #(MODEL) M2 (.in(in[11:8]),  .s(s[1:0]), .y(w[2]));
  mux41_any #(MODEL) M3 (.in(in[15:12]), .s(s[1:0]), .y(w[3]));
  mux41_any #(MODEL) M4 (.in(w),         .s(s[3:2]), .y(y));
endmodule
