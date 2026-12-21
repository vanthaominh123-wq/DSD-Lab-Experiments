// ============================================================================
//  DSD Lab 3 - debounce (question of Experiment 1 / additional exercise 1)
//  Slide switches are NOT debounced on the DE2-115.  The input is first
//  synchronized (2 FFs), then a new value is accepted only after it has been
//  stable for MS milliseconds.
// ============================================================================
`timescale 1ns/1ps
module debounce #(parameter integer CLK_HZ = 50_000_000, parameter integer MS = 10)
  (input clk, input rst_n, input din, output reg dout);
  localparam integer N = CLK_HZ / 1000 * MS;          // clocks of stability required
  localparam integer W = (N > 1) ? $clog2(N + 1) : 1;
  reg s1, s2;                                          // synchronizer FIRST
  reg [W-1:0] cnt;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      s1 <= 1'b0; s2 <= 1'b0; cnt <= 0; dout <= 1'b0;
    end else begin
      s1 <= din; s2 <= s1;
      if (s2 == dout)        cnt <= 0;                 // no change: restart the timer
      else if (cnt == N - 1) begin dout <= s2; cnt <= 0; end   // stable long enough
      else                   cnt <= cnt + 1'b1;
    end
endmodule
