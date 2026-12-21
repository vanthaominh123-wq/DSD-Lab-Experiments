// aludec (ext_ori): ALUOp = 11 is NEW and means OR (for ori)
//   00 add   01 sub   10 look at funct   11 or
module aludec (input      [5:0] funct,
               input      [1:0] aluop,
               output reg [2:0] alucontrol);
  always @(*)
    case (aluop)
      2'b00: alucontrol = 3'b010;            // add
      2'b01: alucontrol = 3'b110;            // sub
      2'b11: alucontrol = 3'b001;            // NEW: or (ori)
      default: case (funct)                  // 10: R-type
        6'b100000: alucontrol = 3'b010;
        6'b100010: alucontrol = 3'b110;
        6'b100100: alucontrol = 3'b000;
        6'b100101: alucontrol = 3'b001;
        6'b101010: alucontrol = 3'b111;
        default:   alucontrol = 3'bxxx;
      endcase
    endcase
endmodule
