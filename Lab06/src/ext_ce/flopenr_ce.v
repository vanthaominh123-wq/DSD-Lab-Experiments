// flopenr_ce: Lab 11 advanced - flopenr with a clock enable: loads only when en (CPU step) AND ld (PCEn / IRWrite)
module flopenr_ce #(parameter WIDTH = 32)
                  (input                  clk, reset, en, ld,
                   input      [WIDTH-1:0] d,
                   output reg [WIDTH-1:0] q);
  always @(posedge clk or posedge reset)
    if (reset)         q <= 0;
    else if (en & ld)  q <= d;
endmodule
