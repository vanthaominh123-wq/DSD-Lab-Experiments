// maindec_onehot: Lab 9 exercise - the same Moore FSM with ONE-HOT state encoding
//   12 flip-flops, one per state; the 4-bit 'state' output is kept (encoded)
//   so that tb_maindec, mips_monitor and the board display stay unchanged
module maindec (input            clk, reset,
                input      [5:0] op,
                output           pcwrite, memwrite, irwrite, regwrite,
                output           alusrca, branch, iord, memtoreg, regdst,
                output     [1:0] alusrcb, pcsrc,
                output     [1:0] aluop,
                output reg [3:0] state);
  parameter LW = 6'b100011, SW = 6'b101011, RTYPE = 6'b000000;
  parameter BEQ = 6'b000100, ADDI = 6'b001000, J = 6'b000010;
  reg  [11:0] s, ns;                 // s[i] = 1 <=> FSM in state Si
  // 1) state register: reset -> only S0 hot
  always @(posedge clk or posedge reset)
    if (reset) s <= 12'b0000_0000_0001;
    else       s <= ns;
  // 2) next-state logic: one equation per flip-flop
  always @(*) begin
    ns = 12'b0;
    ns[0]  = s[4] | s[5] | s[7] | s[8] | s[10] | s[11];
    ns[1]  = s[0];
    ns[2]  = s[1] & (op == LW | op == SW);
    ns[3]  = s[2] & (op == LW);
    ns[4]  = s[3];
    ns[5]  = s[2] & (op != LW);
    ns[6]  = s[1] & (op == RTYPE);
    ns[7]  = s[6];
    ns[8]  = s[1] & (op == BEQ);
    ns[9]  = s[1] & (op == ADDI);
    ns[10] = s[9];
    ns[11] = s[1] & (op == J);
  end
  // encoder for the state output (debug / testbench only)
  integer i;
  always @(*) begin
    state = 4'd0;
    for (i = 0; i < 12; i = i + 1) if (s[i]) state = i[3:0];
  end
  // 3) output logic: each control = OR of the states where it is 1
  assign pcwrite  = s[0] | s[11];
  assign memwrite = s[5];
  assign irwrite  = s[0];
  assign regwrite = s[4] | s[7] | s[10];
  assign alusrca  = s[2] | s[6] | s[8] | s[9];
  assign branch   = s[8];
  assign iord     = s[3] | s[5];
  assign memtoreg = s[4];
  assign regdst   = s[7];
  assign alusrcb  = {s[1] | s[2] | s[9], s[0] | s[1]};
  assign pcsrc    = {s[11], s[8]};
  assign aluop    = {s[6], s[8]};
endmodule
