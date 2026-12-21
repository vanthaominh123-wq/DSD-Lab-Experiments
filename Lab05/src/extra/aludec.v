`timescale 1ns/1ps
// aludec (bonus): 3-bit ALUOp - the main decoder can now ask for add, sub, or, and, slt directly
module aludec (input      [5:0] funct,
               input      [2:0] aluop,
               output reg [2:0] alucontrol);
  always @(*)
    case (aluop)
      3'b000: alucontrol = 3'b010;            // add  (lw, sw, addi, lui)
      3'b001: alucontrol = 3'b110;            // sub  (beq, bne)
      3'b011: alucontrol = 3'b001;            // or   (ori)
      3'b100: alucontrol = 3'b000;            // and  (andi)   bonus
      3'b101: alucontrol = 3'b111;            // slt  (slti)   bonus
      default: case (funct)                   // 010: R-type
        6'b100000: alucontrol = 3'b010;       // add
        6'b100010: alucontrol = 3'b110;       // sub
        6'b100100: alucontrol = 3'b000;       // and
        6'b100101: alucontrol = 3'b001;       // or
        6'b101010: alucontrol = 3'b111;       // slt
        6'b001000: alucontrol = 3'b010;       // jr: ALU not used, defined to avoid x
        default:   alucontrol = 3'bxxx;       // unknown funct
      endcase
    endcase
endmodule
