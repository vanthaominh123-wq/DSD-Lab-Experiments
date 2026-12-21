`timescale 1ns/1ps
// tb_board_prog: own testbench (Lab 8 report) - the DE2-115 top in RUN mode with any program
//   compile with -Ptb_board_prog.MF=\"<64-word hex>\" ; plusargs +final=<file from tools/board_files.py final>
//   +cycles=<n>: SW9 = 1 until the cycle counter (sel 101) reaches n, then every register x1..x31
//   and every memory word of the golden model is read back through the eight digits
module tb_board_prog;
  parameter MF = "riscvtest64.txt";
  reg         CLOCK_50 = 0;
  reg  [3:0]  KEY = 4'b1111;
  reg  [17:0] SW = 0;
  wire [17:0] LEDR;
  wire [8:0]  LEDG;
  wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7;
  reg  [47:0] fin [0:127];
  reg  [1023:0] ff;
  integer     i, n, ncycles, errors = 0;
  reg  [31:0] v;

  top_de2_115 #(.DIV(3), .DB(2), .MEMFILE(MF))
    dut (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR), .LEDG(LEDG),
         .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
  always #10 CLOCK_50 = ~CLOCK_50;

  function [3:0] seg2hex(input [6:0] s);
    case (s)
      7'b1000000: seg2hex = 0;  7'b1111001: seg2hex = 1;  7'b0100100: seg2hex = 2;  7'b0110000: seg2hex = 3;
      7'b0011001: seg2hex = 4;  7'b0010010: seg2hex = 5;  7'b0000010: seg2hex = 6;  7'b1111000: seg2hex = 7;
      7'b0000000: seg2hex = 8;  7'b0010000: seg2hex = 9;  7'b0001000: seg2hex = 10; 7'b0000011: seg2hex = 11;
      7'b1000110: seg2hex = 12; 7'b0100001: seg2hex = 13; 7'b0000110: seg2hex = 14; 7'b0001110: seg2hex = 15;
      default:    seg2hex = 4'hx;
    endcase
  endfunction
  task look(input [2:0] sel, input [4:0] addr, output [31:0] val);
    begin SW[7:5] = sel; SW[4:0] = addr; #1
      val = {seg2hex(HEX7), seg2hex(HEX6), seg2hex(HEX5), seg2hex(HEX4), seg2hex(HEX3), seg2hex(HEX2), seg2hex(HEX1), seg2hex(HEX0)};
    end
  endtask

  initial begin
    for (i = 0; i < 128; i = i + 1) fin[i] = 48'hx;
    if (!$value$plusargs("final=%s", ff)) ff = "sim/riscvtest/board_final.hex";
    if (!$value$plusargs("cycles=%d", ncycles)) ncycles = 40;
    $readmemh(ff, fin);
    KEY[0] = 0; repeat (12) @(posedge CLOCK_50); KEY[0] = 1; repeat (12) @(posedge CLOCK_50);
    SW[9] = 1;                                                   // run mode
    v = 0;
    while (v < ncycles) begin repeat (8) @(posedge CLOCK_50); look(3'b101, 0, v); end
    SW[9] = 0; repeat (40) @(posedge CLOCK_50);
    n = 0;
    for (i = 0; i < 128 && fin[i] !== 48'hx; i = i + 1) begin
      look(fin[i][47:44] == 1 ? 3'b011 : 3'b100, fin[i][36:32], v);
      n = n + 1;
      if (v !== fin[i][31:0]) begin
        errors = errors + 1;
        $display("ERROR %s %0d: shown %h, expected %h", fin[i][47:44] == 1 ? "x" : "Mem word", fin[i][43:32], v, fin[i][31:0]);
      end
    end
    look(3'b101, 0, v);
    $display("board run: %0d registers/words checked after %0d cycles (done LED = %b), %0d errors -> %s",
             n, v, LEDR[9], errors, errors == 0 ? "PASS" : "FAIL");
    $finish;
  end
endmodule
