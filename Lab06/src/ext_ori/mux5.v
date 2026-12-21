// mux5: 5-to-1 multiplexer (ext_ori: ALUSrcB with the new ZeroImm input)
//   s = 000 d0, 001 d1, 010 d2, 011 d3, 100 d4 (others: d4 as well, no latch)
module mux5 #(parameter WIDTH = 32)
            (input      [WIDTH-1:0] d0, d1, d2, d3, d4,
             input      [2:0]       s,
             output reg [WIDTH-1:0] y);
  always @(*)
    case (s)
      3'b000:  y = d0;
      3'b001:  y = d1;
      3'b010:  y = d2;
      3'b011:  y = d3;
      default: y = d4;
    endcase
endmodule
