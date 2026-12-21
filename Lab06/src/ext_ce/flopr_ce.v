// flopr_ce: Lab 11 advanced - flopr with a CLOCK ENABLE (the whole CPU runs on CLOCK_50)
//   en = 1 for one board clock per CPU step; otherwise the register holds
module flopr_ce #(parameter WIDTH = 32)
                (input                  clk, reset, en,
                 input      [WIDTH-1:0] d,
                 output reg [WIDTH-1:0] q);
  always @(posedge clk or posedge reset)
    if (reset)   q <= 0;
    else if (en) q <= d;
endmodule
