`timescale 1ns/1ps
// Testbench - top level on the DE2-115: checks KEY handling + output routing.
// The debounce time is shortened with a defparam so the simulation is fast.
module tb_lab1_top;
  reg         clk = 0;
  reg  [17:0] SW  = 0;
  reg  [3:0]  KEY = 4'b1111;
  wire [17:0] LEDR;
  wire [8:0]  LEDG;
  wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7;
  integer errors = 0;

  lab1_top dut (.CLOCK_50(clk), .SW(SW), .KEY(KEY), .LEDR(LEDR), .LEDG(LEDG),
                .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
                .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
  defparam dut.k0.CNT_MAX = 20'd4;
  defparam dut.k1.CNT_MAX = 20'd4;
  defparam dut.k2.CNT_MAX = 20'd4;
  defparam dut.k3.CNT_MAX = 20'd4;

  always #10 clk = ~clk;   // 50 MHz

  task press(input integer k);
    begin
      KEY[k] = 1'b0; repeat (20) @(posedge clk);
      KEY[k] = 1'b1; repeat (20) @(posedge clk);
    end
  endtask

  task expect(input [8:0] mask, input [8:0] val, input [255:0] msg);
    begin
      #1;
      if ((LEDG & mask) !== (val & mask)) begin
        errors = errors + 1;
        $display("ERROR %0s : exp=%0d model=%0d LEDG=%b expected=%b", msg,
                 dut.exp_no, dut.model, LEDG & mask, val & mask);
      end
    end
  endtask

  integer m, i;
  initial begin
    repeat (5) @(posedge clk);
    // E1, cycle through the 3 models (DF, BH, GL) with a=1 b=0
    SW = 18'b10;
    for (m = 0; m < 3; m = m + 1) begin
      expect(9'h07F, 9'b00_0101010, "E1 a=1 b=0");  // AND0 OR1 NOT0 NAND1 NOR0 XOR1 XNOR0
      press(1);
    end
    if (dut.model !== 0) begin errors = errors + 1; $display("ERROR model did not wrap"); end
    // E3 full adder: 5 models
    press(0); press(0);
    SW = 18'b111;                               // 1+1+1 = 3
    for (m = 0; m < 5; m = m + 1) begin expect(9'h003, 9'd3, "E3 1+1+1"); press(1); end
    // E4: 9 + 8 + 1 = 18
    press(0);
    SW = {9'd0, 1'b1, 4'd9, 4'd8};
    for (m = 0; m < 3; m = m + 1) begin expect(9'h01F, 9'd18, "E4 9+8+1"); press(1); end
    // E6: models DF GL CASE IF, select 2
    press(0); press(0);
    SW = {2'b10, 12'd0, 4'b0100};
    for (m = 0; m < 4; m = m + 1) begin expect(9'h001, 9'd1, "E6 s=2"); press(1); end
    // E7: data = 1 << 11, press KEY2 eleven times
    press(0);
    SW = 18'h00800;
    for (i = 0; i < 16; i = i + 1) begin
      expect(9'h001, (i == 11), "E7 sweep");
      press(2);
    end
    press(3);
    if (dut.exp_no !== 1 || dut.model !== 0) begin errors = errors + 1; $display("ERROR reset"); end
    $display("RESULT top %s  errors=%0d", errors ? "FAIL" : "PASS", errors);
    $finish;
  end
endmodule
