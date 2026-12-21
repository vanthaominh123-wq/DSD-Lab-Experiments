// ============================================================================
//  DSD Lab 3 - key_pulse : synchronizer + falling-edge detector for a push-button
//  Written in Experiment 1 and reused in Experiments 2, 3 and 5.
// ============================================================================
`timescale 1ns/1ps
// key_pulse : KEY is asynchronous to CLOCK_50 and active LOW.
//   1) two flip-flops synchronize it into the clock domain (metastability)
//   2) a third flip-flop remembers the previous value
//   3) pulse = 1 for exactly one clock when the key goes from released (1)
//      to pressed (0)
module key_pulse (input clk, input rst_n, input key_n,
                  output pulse, output pressed);
  reg s1, s2, s3;                    // s1, s2 = synchronizer, s3 = previous value
  always @(posedge clk or negedge rst_n)
    if (!rst_n) {s1, s2, s3} <= 3'b111;          // reset value 1 = released
    else        {s1, s2, s3} <= {key_n, s1, s2};
  assign pulse   = s3 & ~s2;         // was released (1), now pressed (0)
  assign pressed = ~s2;              // synchronized level (s1 may be metastable)
endmodule
