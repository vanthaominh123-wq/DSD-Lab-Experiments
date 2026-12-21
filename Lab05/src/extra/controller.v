`timescale 1ns/1ps
// controller (bonus): + andi, slti, lui, jal, jr
//   jr is an R-type instruction (funct 001000): it takes the PC from R[rs] and writes no register
module controller (input  [5:0] op, funct,
                   input        zero,
                   output       memtoreg, memwrite,
                   output       pcsrc, alusrc,
                   output       regdst, regwrite,
                   output       jump, zeroext, lui, link, jr,
                   output [2:0] alucontrol,
                   output       branch);
  wire [2:0] aluop;
  wire       bne, regwrite_md;
  maindec md (.op(op), .memtoreg(memtoreg), .memwrite(memwrite), .branch(branch), .bne(bne),
              .alusrc(alusrc), .regdst(regdst), .regwrite(regwrite_md), .jump(jump),
              .zeroext(zeroext), .lui(lui), .link(link), .aluop(aluop));
  aludec  ad (.funct(funct), .aluop(aluop), .alucontrol(alucontrol));
  assign jr       = (op == 6'b000000) & (funct == 6'b001000);
  assign regwrite = regwrite_md & ~jr;                // jr writes no register
  assign pcsrc    = (branch & zero) | (bne & ~zero);
endmodule
