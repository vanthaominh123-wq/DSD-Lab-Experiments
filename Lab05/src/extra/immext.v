`timescale 1ns/1ps
// immext (bonus): sign / zero extension (Experiment 6) + lui
//   lui = 1     -> {a, 16'b0}
//   zeroext = 1 -> {16'b0, a}        (ori, andi)
//   otherwise   -> {16{a[15]}, a}    (addi, slti, lw, sw, beq, bne)
module immext (input  [15:0] a,
               input         zeroext, lui,
               output [31:0] y);
  assign y = lui ? {a, 16'b0} : {{16{a[15] & ~zeroext}}, a};
endmodule
