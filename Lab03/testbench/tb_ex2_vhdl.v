// DSD Lab 3 - Experiment 2, VHDL version: lab3_ex2_vhdl (VHDL Moore + Verilog Mealy), same test table
// Student: Van Thao Minh, ID: EEEEIU22097     ModelSim: see sim/modelsim_vhdl.do
`timescale 1ns/1ps
module tb_ex2_vhdl;
  reg clk = 0; always #10 clk = ~clk;
  reg [3:0] key = 4'hF; reg [17:0] sw = 0;
  wire [17:0] ledr; wire [8:0] ledg; wire [6:0] h0,h1,h2,h3,h4,h5,h6,h7;
  integer errors = 0, i;
  lab3_ex2_vhdl dut (.CLOCK_50(clk), .KEY(key), .SW(sw), .LEDR(ledr), .LEDG(ledg),
                     .HEX0(h0), .HEX1(h1), .HEX2(h2), .HEX3(h3), .HEX4(h4), .HEX5(h5), .HEX6(h6), .HEX7(h7));
  reg [10:0] bits    = 11'b1_0_1_1_0_1_1_1_0_1_1;
  reg [32:0] moore_s = {3'd1,3'd2,3'd3,3'd4,3'd2,3'd3,3'd4,3'd1,3'd2,3'd3,3'd4};
  reg [21:0] mealy_s = {2'd1,2'd2,2'd3,2'd1,2'd2,2'd3,2'd1,2'd1,2'd2,2'd3,2'd1};
  task clocks(input integer c); begin repeat (c) @(posedge clk); #1; end endtask
  initial begin
    $display("Lab 3 Ex2 VHDL Moore - student: Van Thao Minh, ID: EEEEIU22097");
    key[3] = 0; clocks(3); key[3] = 1; clocks(3);
    for (i = 0; i < 11; i = i + 1) begin
      sw[0] = bits[10-i]; clocks(2);
      key[1] = 0; clocks(6); key[1] = 1; clocks(4);
      $display("  bit %2d x=%b | VHDL Moore st=%0d z=%b | Mealy st=%0d z=%b", i+1, sw[0], dut.st_moore, ledg[0], dut.st_mealy, ledg[1]);
      if (dut.st_moore !== moore_s[32-3*i -: 3] || ledg[0] !== (moore_s[32-3*i -: 3] == 3'd4) || dut.st_mealy !== mealy_s[21-2*i -: 2])
        errors = errors + 1;
    end
    if (dut.hits !== 8'd3 || dut.history !== 8'b10111011) errors = errors + 1;
    $display("  hits = %0d, history = %b", dut.hits, dut.history);
    $display("RESULT %0d errors -> %0s", errors, errors == 0 ? "PASS" : "FAIL");
    $finish;
  end
endmodule
