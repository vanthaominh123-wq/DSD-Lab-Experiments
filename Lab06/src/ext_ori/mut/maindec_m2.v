// maindec (ext_ori): Lab 12 - main FSM extended with ori rt, rs, imm
//   NEW: states ORIEX (S12) and ORIWB (S13); ALUSrcB is 3 bits (100 = ZeroImm)
//   control word now 16 bits: {PCWrite, MemWrite, IRWrite, RegWrite, ALUSrcA, Branch,
//                              IorD, MemtoReg, RegDst, ALUSrcB[2:0], PCSrc[1:0], ALUOp[1:0]}
module maindec (input            clk, reset,
                input      [5:0] op,
                output           pcwrite, memwrite, irwrite, regwrite,
                output           alusrca, branch, iord, memtoreg, regdst,
                output     [2:0] alusrcb,
                output     [1:0] pcsrc,
                output     [1:0] aluop,
                output reg [3:0] state);
  parameter FETCH   = 4'd0,  DECODE  = 4'd1,  MEMADR = 4'd2,  MEMRD  = 4'd3;
  parameter MEMWB   = 4'd4,  MEMWR   = 4'd5,  RTYPEEX = 4'd6, RTYPEWB = 4'd7;
  parameter BEQEX   = 4'd8,  ADDIEX  = 4'd9,  ADDIWB = 4'd10, JEX    = 4'd11;
  parameter ORIEX   = 4'd12;  // NEW S12  ALUOut <- A | ZeroImm
  parameter ORIWB   = 4'd13;  // NEW S13  R[rt] <- ALUOut
  parameter LW = 6'b100011, SW = 6'b101011, RTYPE = 6'b000000;
  parameter BEQ = 6'b000100, ADDI = 6'b001000, J = 6'b000010;
  parameter ORI = 6'b001101;                                  // NEW opcode 0x0D

  reg [3:0]  nextstate;
  reg [15:0] controls;

  always @(posedge clk or posedge reset)
    if (reset) state <= FETCH;
    else       state <= nextstate;

  always @(*)
    case (state)
      FETCH:   nextstate = DECODE;
      DECODE:  case (op)
                 LW:      nextstate = MEMADR;
                 SW:      nextstate = MEMADR;
                 RTYPE:   nextstate = RTYPEEX;
                 BEQ:     nextstate = BEQEX;
                 ADDI:    nextstate = ADDIEX;
                 J:       nextstate = JEX;
                 ORI:     nextstate = ORIEX;                  // NEW
                 default: nextstate = 4'bx;
               endcase
      MEMADR:  nextstate = (op == LW) ? MEMRD : MEMWR;
      MEMRD:   nextstate = MEMWB;
      MEMWB:   nextstate = FETCH;
      MEMWR:   nextstate = FETCH;
      RTYPEEX: nextstate = RTYPEWB;
      RTYPEWB: nextstate = FETCH;
      BEQEX:   nextstate = FETCH;
      ADDIEX:  nextstate = ADDIWB;
      ADDIWB:  nextstate = FETCH;
      JEX:     nextstate = FETCH;
      ORIEX:   nextstate = ORIWB;                             // NEW
      ORIWB:   nextstate = FETCH;                             // NEW
      default: nextstate = 4'bx;
    endcase

  assign {pcwrite, memwrite, irwrite, regwrite, alusrca, branch, iord,
          memtoreg, regdst, alusrcb, pcsrc, aluop} = controls;
  always @(*)
    case (state)                 // pmirabimr  bbb pp aa
      FETCH:   controls = 16'b101000000_001_00_00;
      DECODE:  controls = 16'b000000000_011_00_00;
      MEMADR:  controls = 16'b000010000_010_00_00;
      MEMRD:   controls = 16'b000000100_000_00_00;
      MEMWB:   controls = 16'b000100010_000_00_00;
      MEMWR:   controls = 16'b010000100_000_00_00;
      RTYPEEX: controls = 16'b000010000_000_00_10;
      RTYPEWB: controls = 16'b000100001_000_00_00;
      BEQEX:   controls = 16'b000011000_000_01_01;
      ADDIEX:  controls = 16'b000010000_010_00_00;
      ADDIWB:  controls = 16'b000100000_000_00_00;
      JEX:     controls = 16'b100000000_000_10_00;
      ORIEX:   controls = 16'b000010000_100_00_00;            // MUTANT M2: ALUOp = 00 (add instead of or)
      ORIWB:   controls = 16'b000100000_000_00_00;            // NEW RegWrite, RegDst=0 (rt), MemtoReg=0
      default: controls = 16'bx;
    endcase
endmodule
