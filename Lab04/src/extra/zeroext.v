`timescale 1ns/1ps
// zeroext: 16-bit immediate -> 32 bits with ZEROS in the upper half (andi, ori, xori)
//   Experiment 6, question 3 and additional exercise 1 - Van Thao Minh, EEEEIU22097
module zeroext (input  [15:0] a,
                output [31:0] y);
  assign y = {16'b0, a};
endmodule

// extimm: sign or zero extension chosen by a control bit (zext = 1 for andi / ori)
module extimm (input  [15:0] a,
               input         zext,
               output [31:0] y);
  wire [31:0] se, ze;
  signext    s  (.a(a), .y(se));
  zeroext    z  (.a(a), .y(ze));
  mux2 #(32) m  (.d0(se), .d1(ze), .s(zext), .y(y));
endmodule
