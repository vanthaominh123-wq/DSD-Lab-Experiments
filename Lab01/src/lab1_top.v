// ============================================================================
// DSD Lab 1 - Basic Combinational Logic Circuits
// Top-level demo for the Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
//
// ONE bitstream contains all 7 experiments and all modelling styles.
//
//   KEY[0] : next experiment  (E1 -> E2 -> ... -> E7 -> E1)
//   KEY[1] : next model       (dF -> bH -> GL -> CA -> IF, only those that exist)
//   KEY[2] : Experiment 7 only - increment the 4-bit select S (0..15)
//   KEY[3] : reset  (E1, dF, S = 0)
//
//   HEX7 HEX6 : "E" + experiment number
//   HEX5 HEX4 : model   dF = Dataflow     bH = Behavioral   GL = Gate level
//                       CA = Behavioral (case)   IF = Behavioral (if-else)
//   LEDR[17:0]: mirror of SW[17:0] (shows the inputs)
//
//   Exp | inputs                               | outputs
//   ----+--------------------------------------+------------------------------------
//   E1  | a=SW1  b=SW0                          | LEDG6..0 = AND OR NOT NAND NOR XOR XNOR
//   E2  | a=SW1  b=SW0                          | LEDG1=Cout LEDG0=S   HEX0 = a+b
//   E3  | a=SW2  b=SW1  cin=SW0                 | LEDG1=Cout LEDG0=S   HEX0 = a+b+cin
//   E4  | A=SW7..4  B=SW3..0  Cin=SW8           | LEDG4=Cout LEDG3..0=S
//       |                                       | HEX3=A HEX2=B HEX1HEX0={Cout,S} (hex)
//   E5  | i0=SW0 i1=SW1 sel=SW17                | LEDG0=y   HEX0 = sel
//   E6  | i0..i3=SW0..SW3 s1=SW17 s0=SW16       | LEDG0=y   HEX0 = {s1,s0}
//   E7  | in[15:0]=SW15..SW0  S from KEY[2]     | LEDG0=y   HEX1HEX0 = S (decimal)
// ============================================================================
module lab1_top (
  input         CLOCK_50,
  input  [17:0] SW,
  input  [3:0]  KEY,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
  // ------------------------------------------------------------ model codes
  localparam M_DF = 3'd0, M_BH = 3'd1, M_GL = 3'd2, M_CA = 3'd3, M_IF = 3'd4;

  // which models exist for each experiment (bit n = model n)
  function [4:0] valid_models (input [2:0] e);
    case (e)
      3'd3:         valid_models = 5'b11111;   // DF BH GL CASE IF
      3'd6, 3'd7:   valid_models = 5'b11101;   // DF GL CASE IF
      default:      valid_models = 5'b00111;   // DF BH GL
    endcase
  endfunction

  // ------------------------------------------------------------ push buttons
  wire p_exp, p_model, p_sel, p_rst;
  key_press k0 (.clk(CLOCK_50), .key_n(KEY[0]), .pressed(p_exp));
  key_press k1 (.clk(CLOCK_50), .key_n(KEY[1]), .pressed(p_model));
  key_press k2 (.clk(CLOCK_50), .key_n(KEY[2]), .pressed(p_sel));
  key_press k3 (.clk(CLOCK_50), .key_n(KEY[3]), .pressed(p_rst));

  reg [2:0] exp_no = 3'd1;
  reg [2:0] model  = M_DF;
  reg [3:0] sel16  = 4'd0;

  // next valid model after the current one (wraps around 0..4)
  wire [4:0] vm = valid_models(exp_no);
  reg  [2:0] next_model;
  reg        found;
  integer    k, idx;
  always @(*) begin
    next_model = M_DF;
    found      = 1'b0;
    for (k = 1; k <= 4; k = k + 1) begin
      idx = (model + k) % 5;
      if (!found && vm[idx]) begin
        next_model = idx[2:0];
        found      = 1'b1;
      end
    end
  end

  always @(posedge CLOCK_50) begin
    if (p_rst) begin
      exp_no <= 3'd1;
      model  <= M_DF;
      sel16  <= 4'd0;
    end else begin
      if (p_exp) begin
        exp_no <= (exp_no == 3'd7) ? 3'd1 : exp_no + 3'd1;
        model  <= M_DF;                 // dataflow exists for every experiment
      end else if (p_model) begin
        model  <= next_model;
      end
      if (p_sel) sel16 <= sel16 + 4'd1;
    end
  end

  // ============================================================ Experiment 1
  wire [6:0] g_df, g_bh, g_gl;   // {and, or, not, nand, nor, xor, xnor}
  allgate_DF e1_df (SW[1], SW[0], g_df[6], g_df[5], g_df[4], g_df[3], g_df[2], g_df[1], g_df[0]);
  allgate_BH e1_bh (SW[1], SW[0], g_bh[6], g_bh[5], g_bh[4], g_bh[3], g_bh[2], g_bh[1], g_bh[0]);
  allgate_GL e1_gl (SW[1], SW[0], g_gl[6], g_gl[5], g_gl[4], g_gl[3], g_gl[2], g_gl[1], g_gl[0]);
  wire [6:0] e1_out = (model == M_BH) ? g_bh : (model == M_GL) ? g_gl : g_df;

  // ============================================================ Experiment 2
  wire ha_s_df, ha_c_df, ha_s_bh, ha_c_bh, ha_s_gl, ha_c_gl;
  half_adder_dataflow   e2_df (.a(SW[1]), .b(SW[0]), .s(ha_s_df), .Cout(ha_c_df));
  half_adder_behavior   e2_bh (.sum(ha_s_bh), .carry(ha_c_bh), .a(SW[1]), .b(SW[0]));
  half_adder_structural e2_gl (.a(SW[1]), .b(SW[0]), .s(ha_s_gl), .Cout(ha_c_gl));
  wire [1:0] e2_out = (model == M_BH) ? {ha_c_bh, ha_s_bh} :
                      (model == M_GL) ? {ha_c_gl, ha_s_gl} : {ha_c_df, ha_s_df};

  // ============================================================ Experiment 3
  wire [1:0] fa_df, fa_bh, fa_gl, fa_ca, fa_if;   // {Cout, S}
  full_adder_DF   e3_df (.a(SW[2]), .b(SW[1]), .cin(SW[0]), .S(fa_df[0]), .Cout(fa_df[1]));
  full_adder_BH   e3_bh (.a(SW[2]), .b(SW[1]), .c(SW[0]), .sum(fa_bh[0]), .carry(fa_bh[1]));
  full_adder_STRU e3_gl (.A(SW[2]), .B(SW[1]), .Cin(SW[0]), .Sum(fa_gl[0]), .Carry(fa_gl[1]));
  full_adder_BH1  e3_ca (.A(SW[2]), .B(SW[1]), .Cin(SW[0]), .S(fa_ca[0]), .Cout(fa_ca[1]));
  full_adder_IF   e3_if (.A(SW[2]), .B(SW[1]), .Cin(SW[0]), .S(fa_if[0]), .Cout(fa_if[1]));
  reg [1:0] e3_out;
  always @(*) begin
    case (model)
      M_BH:    e3_out = fa_bh;
      M_GL:    e3_out = fa_gl;
      M_CA:    e3_out = fa_ca;
      M_IF:    e3_out = fa_if;
      default: e3_out = fa_df;
    endcase
  end

  // ============================================================ Experiment 4
  wire [4:0] rca_df, rca_bh, rca_gl;   // {Cout, S[3:0]}
  Four_bit_Adder_DF   e4_df (.A(SW[7:4]), .B(SW[3:0]), .Cin(SW[8]), .Sum(rca_df[3:0]), .Cout(rca_df[4]));
  Four_bit_Adder_BH   e4_bh (.A(SW[7:4]), .B(SW[3:0]), .Cin(SW[8]), .Sum(rca_bh[3:0]), .Cout(rca_bh[4]));
  four_bit_adder_STRU e4_gl (.cin(SW[8]), .a(SW[7:4]), .b(SW[3:0]), .s(rca_gl[3:0]), .cout(rca_gl[4]));
  wire [4:0] e4_out = (model == M_BH) ? rca_bh : (model == M_GL) ? rca_gl : rca_df;

  // ============================================================ Experiment 5
  wire m2_df, m2_bh, m2_gl;
  mux21_data_flow   e5_df (.i0(SW[0]), .i1(SW[1]), .sel(SW[17]), .y(m2_df));
  mux21_behavioural e5_bh (.i0(SW[0]), .i1(SW[1]), .sel(SW[17]), .y(m2_bh));
  mux21_structural  e5_gl (.i0(SW[0]), .i1(SW[1]), .sel(SW[17]), .y(m2_gl));
  wire e5_out = (model == M_BH) ? m2_bh : (model == M_GL) ? m2_gl : m2_df;

  // ============================================================ Experiment 6
  wire m4_df, m4_gl, m4_ca, m4_if;
  mux41_df         e6_df (.i0(SW[0]), .i1(SW[1]), .i2(SW[2]), .i3(SW[3]), .s0(SW[16]), .s1(SW[17]), .y(m4_df));
  mux41_structural e6_gl (.i0(SW[0]), .i1(SW[1]), .i2(SW[2]), .i3(SW[3]), .s0(SW[16]), .s1(SW[17]), .y(m4_gl));
  mux41beh_v2      e6_ca (.in(SW[3:0]), .s(SW[17:16]), .y(m4_ca));
  mux41beh_v1      e6_if (.in(SW[3:0]), .s(SW[17:16]), .y(m4_if));
  wire e6_out = (model == M_GL) ? m4_gl : (model == M_CA) ? m4_ca :
                (model == M_IF) ? m4_if : m4_df;

  // ============================================================ Experiment 7
  wire m16_df, m16_gl, m16_ca, m16_if;
  mux161_structural #(.MODEL(0)) e7_df (.in(SW[15:0]), .s(sel16), .y(m16_df));
  mux161_structural #(.MODEL(2)) e7_gl (.in(SW[15:0]), .s(sel16), .y(m16_gl));
  mux161_structural #(.MODEL(3)) e7_ca (.in(SW[15:0]), .s(sel16), .y(m16_ca));
  mux161_structural #(.MODEL(4)) e7_if (.in(SW[15:0]), .s(sel16), .y(m16_if));
  wire e7_out = (model == M_GL) ? m16_gl : (model == M_CA) ? m16_ca :
                (model == M_IF) ? m16_if : m16_df;

  // ============================================================ outputs
  localparam BLANK = 5'd31;
  localparam C_H = 5'd16, C_G = 5'd17, C_L = 5'd18, C_I = 5'd19;

  reg [8:0] ledg;
  reg [4:0] d3, d2, d1, d0;          // codes for HEX3..HEX0
  always @(*) begin
    ledg = 9'd0;
    d3 = BLANK; d2 = BLANK; d1 = BLANK; d0 = BLANK;
    case (exp_no)
      3'd1: ledg[6:0] = e1_out;
      3'd2: begin ledg[1:0] = e2_out; d0 = {3'b000, e2_out}; end
      3'd3: begin ledg[1:0] = e3_out; d0 = {3'b000, e3_out}; end
      3'd4: begin
              ledg[4:0] = e4_out;
              d3 = {1'b0, SW[7:4]};
              d2 = {1'b0, SW[3:0]};
              d1 = {4'b0000, e4_out[4]};
              d0 = {1'b0, e4_out[3:0]};
            end
      3'd5: begin ledg[0] = e5_out; d0 = {4'b0000, SW[17]}; end
      3'd6: begin ledg[0] = e6_out; d0 = {3'b000, SW[17:16]}; end
      3'd7: begin
              ledg[0] = e7_out;
              d1 = (sel16 >= 4'd10) ? 5'd1 : 5'd0;
              d0 = (sel16 >= 4'd10) ? {1'b0, sel16 - 4'd10} : {1'b0, sel16};
            end
      default: ;
    endcase
  end

  // model name on HEX5 HEX4
  reg [4:0] m5, m4;
  always @(*) begin
    case (model)
      M_DF: begin m5 = 5'd13; m4 = 5'd15; end   // d F
      M_BH: begin m5 = 5'd11; m4 = C_H;   end   // b H
      M_GL: begin m5 = C_G;   m4 = C_L;   end   // G L
      M_CA: begin m5 = 5'd12; m4 = 5'd10; end   // C A
      default: begin m5 = C_I; m4 = 5'd15; end  // I F
    endcase
  end

  assign LEDR = SW;
  assign LEDG = ledg;

  seg7 h7 (.code(5'd14),            .seg(HEX7));   // E
  seg7 h6 (.code({2'b00, exp_no}),  .seg(HEX6));   // experiment number
  seg7 h5 (.code(m5), .seg(HEX5));
  seg7 h4 (.code(m4), .seg(HEX4));
  seg7 h3 (.code(d3), .seg(HEX3));
  seg7 h2 (.code(d2), .seg(HEX2));
  seg7 h1 (.code(d1), .seg(HEX1));
  seg7 h0 (.code(d0), .seg(HEX0));
endmodule
