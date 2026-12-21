`timescale 1ns/1ps
// maindec (bonus): Experiment 6 decoder + andi, slti, lui, jal     (Van Thao Minh, EEEEIU22097)
//   controls = {regwrite, regdst, alusrc, branch, bne, memwrite, memtoreg, jump, zeroext, lui, link, aluop[2:0]}
//   aluop: 000 add  001 sub  010 R-type (funct)  011 or  100 and  101 slt
//   lui  = 1: the immediate unit gives {imm, 16'b0}; the ALU adds it to R[rs] = $0
//   link = 1: jal writes PC + 4 into register 31 ($ra)
module maindec (input  [5:0] op,
                output       memtoreg, memwrite, branch, bne, alusrc,
                output       regdst, regwrite, jump, zeroext, lui, link,
                output [2:0] aluop);
  reg [13:0] controls;
  assign {regwrite, regdst, alusrc, branch, bne, memwrite,
          memtoreg, jump, zeroext, lui, link, aluop} = controls;
  always @(*)
    case (op)
      6'b000000: controls = 14'b11000000000_010;  // R-type (and jr, see controller)
      6'b100011: controls = 14'b10100010000_000;  // lw
      6'b101011: controls = 14'b00100100000_000;  // sw
      6'b000100: controls = 14'b00010000000_001;  // beq
      6'b000101: controls = 14'b00001000000_001;  // bne
      6'b001000: controls = 14'b10100000000_000;  // addi
      6'b001101: controls = 14'b10100000100_011;  // ori   zero-extend, OR
      6'b001100: controls = 14'b10100000100_100;  // andi  zero-extend, AND   (bonus)
      6'b001010: controls = 14'b10100000000_101;  // slti  sign-extend, SLT   (bonus)
      6'b001111: controls = 14'b10100000010_000;  // lui   imm << 16, add $0  (bonus)
      6'b000010: controls = 14'b00000001000_000;  // j
      6'b000011: controls = 14'b10000001001_000;  // jal   $ra = PC + 4, jump (bonus)
      default:   controls = 14'bxxxxxxxxxxx_xxx;  // illegal opcode
    endcase
endmodule
