// ============================================================================
//  DSD Lab 3 - common modules (from Lab 2): hex7seg and tick_gen
// ============================================================================
`timescale 1ns/1ps
// hex7seg : 4-bit hex digit -> active-low 7-segment pattern (gfedcba)
module hex7seg (input [3:0] hex, output reg [6:0] seg);
  always @(*)
    case (hex)                    //  gfedcba
      4'h0: seg = 7'b1000000;
      4'h1: seg = 7'b1111001;
      4'h2: seg = 7'b0100100;
      4'h3: seg = 7'b0110000;
      4'h4: seg = 7'b0011001;
      4'h5: seg = 7'b0010010;
      4'h6: seg = 7'b0000010;
      4'h7: seg = 7'b1111000;
      4'h8: seg = 7'b0000000;
      4'h9: seg = 7'b0010000;
      4'hA: seg = 7'b0001000;
      4'hB: seg = 7'b0000011;
      4'hC: seg = 7'b1000110;
      4'hD: seg = 7'b0100001;
      4'hE: seg = 7'b0000110;
      default: seg = 7'b0001110;  // F
    endcase
endmodule

// tick_gen : one-clock enable pulse every N clocks (clock enable, NOT a new clock)
module tick_gen #(parameter integer N = 50_000_000)
  (input clk, input rst_n, output reg tick);
  localparam W = (N > 1) ? $clog2(N) : 1;
  reg [W-1:0] cnt;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      cnt  <= {W{1'b0}};
      tick <= 1'b0;
    end else if (cnt == N - 1) begin
      cnt  <= {W{1'b0}};
      tick <= 1'b1;
    end else begin
      cnt  <= cnt + 1'b1;
      tick <= 1'b0;
    end
endmodule
