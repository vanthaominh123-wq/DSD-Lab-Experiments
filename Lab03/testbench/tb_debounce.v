// tb_debounce - Van Thao Minh, EEEEIU22097. CLK_HZ = 100 000, MS = 1 -> N = 100 clocks
`timescale 1ns/1ps
module tb_debounce;
  reg clk = 0, rst_n = 0, din = 0; wire dout; integer i, edges = 0, errors = 0; reg prev = 0;
  always #10 clk = ~clk;
  debounce #(.CLK_HZ(100_000), .MS(1)) dut (.clk(clk), .rst_n(rst_n), .din(din), .dout(dout));
  always @(posedge clk) begin if (dout != prev) edges = edges + 1; prev = dout; end
  initial begin
    $display("tb_debounce - student: Van Thao Minh, ID: EEEEIU22097  (N = 100 clocks)");
    #50 rst_n = 1;
    for (i = 0; i < 12; i = i + 1) begin din = ~din; #(200 + 130*i); end   // bouncing: 12 short pulses
    din = 1; #3000;
    $display("  after bouncing + stable 1 : dout = %b, output edges = %0d", dout, edges);
    if (dout !== 1 || edges !== 1) errors = errors + 1;
    for (i = 0; i < 8; i = i + 1) begin din = ~din; #(150 + 90*i); end
    din = 0; #3000;
    $display("  after bouncing + stable 0 : dout = %b, output edges = %0d", dout, edges);
    if (dout !== 0 || edges !== 2) errors = errors + 1;
    $display("RESULT %0d errors -> %0s", errors, errors == 0 ? "PASS" : "FAIL");
    $finish;
  end
endmodule
