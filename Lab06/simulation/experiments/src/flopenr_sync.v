// flopenr_sync: Lab 2 check question - SYNCHRONOUS reset version of flopenr
module flopenr #(parameter WIDTH = 32)
               (input                  clk, reset, en,
                input      [WIDTH-1:0] d,
                output reg [WIDTH-1:0] q);
  always @(posedge clk)               // reset is only seen at a rising edge
    if (reset)   q <= 0;
    else if (en) q <= d;
endmodule
