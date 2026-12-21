`timescale 1ns/1ps
// tb_top_de2_115: own testbench of the DE2-115 top level (Lab 8 report, Lab Exercise 17)
//   drives the real pins of top_de2_115 (KEY active low, SW), decodes the eight seven-segment digits
//   back into a number and compares every STEP press with the reference board table
//   (sim/board_steps.hex, made by tools/board_files.py from logs/tb_board.log of the code pack)
module tb_top_de2_115;   // gate-level copy (sim/gatelevel)
  reg         CLOCK_50 = 0;
  reg  [3:0]  KEY = 4'b1111;
  reg  [17:0] SW = 0;
  wire [17:0] LEDR;
  wire [8:0]  LEDG;
  wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7;
  integer     k, errors = 0;
  reg  [87:0] exp [0:26];

  top_de2_115   // gate-level netlist of Quartus (revision gl_ram / gl_ram_auto: DIV 3, DB 2, riscvtest64.txt)
    dut (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR), .LEDG(LEDG),
         .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
  always #10 CLOCK_50 = ~CLOCK_50;

  // seven-segment pattern (active low, {g..a}) -> hex digit; 'x' (16) for an illegal pattern
  function [4:0] seg2hex(input [6:0] s);
    case (s)
      7'b1000000: seg2hex = 0;  7'b1111001: seg2hex = 1;  7'b0100100: seg2hex = 2;  7'b0110000: seg2hex = 3;
      7'b0011001: seg2hex = 4;  7'b0010010: seg2hex = 5;  7'b0000010: seg2hex = 6;  7'b1111000: seg2hex = 7;
      7'b0000000: seg2hex = 8;  7'b0010000: seg2hex = 9;  7'b0001000: seg2hex = 10; 7'b0000011: seg2hex = 11;
      7'b1000110: seg2hex = 12; 7'b0100001: seg2hex = 13; 7'b0000110: seg2hex = 14; 7'b0001110: seg2hex = 15;
      default:    seg2hex = 16;
    endcase
  endfunction
  function [31:0] shown(input dummy);
    reg [4:0] d [0:7]; integer i;
    begin
      d[0] = seg2hex(HEX0); d[1] = seg2hex(HEX1); d[2] = seg2hex(HEX2); d[3] = seg2hex(HEX3);
      d[4] = seg2hex(HEX4); d[5] = seg2hex(HEX5); d[6] = seg2hex(HEX6); d[7] = seg2hex(HEX7);
      shown = 0;
      for (i = 0; i < 8; i = i + 1) shown = shown | ((d[i] > 15 ? 32'hx : d[i]) << (4 * i));
    end
  endfunction

  task press(input integer key);                 // 0 = KEY0 reset, 1 = KEY1 step
    begin
      KEY[key] = 0; repeat (12) @(posedge CLOCK_50);
      KEY[key] = 1; repeat (12) @(posedge CLOCK_50);
    end
  endtask
  task look(input [2:0] sel, input [4:0] addr, output [31:0] v);
    begin SW[7:5] = sel; SW[4:0] = addr; #1 v = shown(0); end
  endtask
  task check(input [8*14-1:0] what, input [31:0] got, input [31:0] want);
    if (got !== want) begin
      errors = errors + 1;
      $display("ERROR press %0d: %0s shown %h, expected %h", k, what, got, want);
    end
  endtask

  reg [31:0] pc, ins, cyc, v;
  reg [6:0]  hz;
  initial begin
    $readmemh("sim/board_steps.hex", exp);
    $dumpfile("sim/tb_top_de2_115.vcd"); $dumpvars(0, tb_top_de2_115);
    press(0);
    $display("press | HEX7..0 sel=101  sel=000  sel=001  | LEDR9..0   LEDG8..0  | FAE FBE FlE FlD StD MemW done");
    for (k = 0; k <= 26; k = k + 1) begin
      look(3'b101, 0, cyc); look(3'b000, 0, pc); look(3'b001, 0, ins);
      hz = {LEDG[1:0], LEDG[3:2], LEDR[2], LEDR[1], LEDR[0]};
      $display(" %3d  | %h %h %h | %b %b |  %b  %b   %b   %b   %b   %b    %b",
               k, cyc, pc, ins, LEDR[9:0], LEDG, hz[6:5], hz[4:3], hz[2], hz[1], hz[0], LEDR[8], LEDR[9]);
      check("cycle counter", cyc, {24'b0, exp[k][87:80]});
      check("PCF", pc, exp[k][79:48]);
      check("InstrD", ins, exp[k][47:16]);
      check("hazard LEDs", {25'b0, hz}, {25'b0, exp[k][14:8]});
      check("MemWrite LED", LEDR[8], exp[k][1]);
      check("done LEDR9", LEDR[9], exp[k][0]);
      check("done LEDG8", LEDG[8], exp[k][0]);
      check("LEDG7..5=sel", LEDG[7:5], 3'b001);
      check("LEDR17..10", LEDR[17:10], 8'b0);
      press(1);
    end
    look(3'b011, 5'd2, v);  $display("x2       (sel 011, addr 00010) = %h", v); check("x2", v, 25);
    look(3'b011, 5'd9, v);  $display("x9       (sel 011, addr 01001) = %h", v); check("x9", v, 18);
    look(3'b011, 5'd3, v);  $display("x3       (sel 011, addr 00011) = %h", v); check("x3", v, 32'h44);
    look(3'b100, 5'd25, v); $display("Mem[100] (sel 100, addr 11001) = %h", v); check("Mem[100]", v, 25);
    look(3'b100, 5'd24, v); $display("Mem[96]  (sel 100, addr 11000) = %h", v); check("Mem[96]", v, 7);
    look(3'b101, 5'd0, v);  $display("cycles   (sel 101)             = %0d", v); check("cycles", v, 27);
    SW[9] = 1; repeat (400) @(posedge CLOCK_50); SW[9] = 0; repeat (40) @(posedge CLOCK_50);
    look(3'b000, 0, v); $display("run mode (SW9 = 1): PCF = %h", v);
    if (v != 32'h50 && v != 32'h54 && v != 32'h58) begin errors = errors + 1; $display("ERROR run mode left the final loop"); end
    if (errors == 0) $display("top_de2_115: 0 errors -> PASS"); else $display("top_de2_115: %0d errors -> FAIL", errors);
    $finish;
  end
endmodule
