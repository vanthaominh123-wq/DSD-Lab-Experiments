`timescale 1ns/1ps
// ============================================================================
//  Extra testbench: prints the test tables of the lab manual and short
//  waveform traces (H,/V, lines) used for the figures of the report.
//  Run: iverilog -g2012 -s tb_lab2_waves -o w ../rtl/lab2_ex[1-5].v ../tb/tb_lab2_waves.v
// ============================================================================
module tb_lab2_waves;
  integer f, i;
  // ---------------- Ex1 top level
  reg  [17:0] SW = 18'h3FFFF; reg [3:0] KEY = 4'hF; reg clk = 0;
  wire [17:0] LR1; wire [8:0] LG1; wire [6:0] H1[0:7];
  lab2_ex1 #(.STUDENT_ID(16'h2097)) e1 (clk, KEY, SW, LR1, LG1, H1[0], H1[1], H1[2], H1[3], H1[4], H1[5], H1[6], H1[7]);
  // ---------------- Ex2 ALU
  reg [3:0] a, b; reg [2:0] op; wire [3:0] y; wire c, v, z, n;
  alu4 alu (.a(a), .b(b), .op(op), .y(y), .c(c), .v(v), .z(z), .n(n));
  // ---------------- Ex3 storage elements
  reg d = 0, g = 0, mclk = 0, rs = 1;
  wire ql, qa, qs;
  d_latch   l1 (.g(g), .d(d), .q(ql));
  dff_async f1 (.clk(mclk), .rst_n(rs), .d(d), .q(qa));
  dff_sync  f2 (.clk(mclk), .rst_n(rs), .d(d), .q(qs));
  // ---------------- Ex4 tick + two counters (N = 4)
  reg rst_n = 0; always #10 clk = ~clk;
  wire tick, c0, c1; wire [3:0] s0, s1;
  tick_gen #(.N(4)) tg (.clk(clk), .rst_n(rst_n), .tick(tick));
  bcd_counter #(.MAX(4'd9)) u0 (.clk(clk), .rst_n(rst_n), .clr(1'b0), .en(tick), .q(s0), .co(c0));
  bcd_counter #(.MAX(4'd5)) u1 (.clk(clk), .rst_n(rst_n), .clr(1'b0), .en(c0),   .q(s1), .co(c1));
  // ---------------- Ex5 LFSR + 6-bit knight rider
  wire [7:0] lq; wire [5:0] kr;
  lfsr8 lf (.clk(clk), .rst_n(rst_n), .en(1'b1), .load(1'b0), .seed(8'h01), .q(lq));
  knight_rider #(6) k6 (.clk(clk), .rst_n(rst_n), .en(1'b1), .q(kr));

  function [7:0] ch(input [6:0] s);          // 7-seg pattern -> character
    case (s)
      7'b1000000: ch="0"; 7'b1111001: ch="1"; 7'b0100100: ch="2"; 7'b0110000: ch="3";
      7'b0011001: ch="4"; 7'b0010010: ch="5"; 7'b0000010: ch="6"; 7'b1111000: ch="7";
      7'b0000000: ch="8"; 7'b0010000: ch="9"; 7'b0001000: ch="A"; 7'b0000011: ch="b";
      7'b1000110: ch="C"; 7'b0100001: ch="d"; 7'b0000110: ch="E"; 7'b0001110: ch="F";
      7'b1111111: ch="-"; default: ch="?";
    endcase
  endfunction

  task ex1_row(input [17:0] sw);
    begin SW = sw; #1;
      $fdisplay(f, "EX1,%h,%b,%s%s%s%s %s%s%s%s", sw[15:0], sw[17],
        ch(H1[7]), ch(H1[6]), ch(H1[5]), ch(H1[4]), ch(H1[3]), ch(H1[2]), ch(H1[1]), ch(H1[0]));
    end
  endtask
  task alu_row(input [3:0] ia, input [3:0] ib, input [2:0] iop);
    begin a = ia; b = ib; op = iop; #1;
      $fdisplay(f, "EX2,%h,%h,%b,%h,%b%b%b%b", a, b, op, y, n, v, c, z);
    end
  endtask
  task ex3_step;            // one sample of the storage-element trace
    begin #5; $fdisplay(f, "W3,%0t,%b,%b,%b,%b,%b,%b,%b", $time, d, g, mclk, rs, ql, qa, qs); end
  endtask

  initial begin
    f = $fopen("tb_lab2_waves.log");
    // ---- Ex1 test table
    ex1_row(18'h00000); ex1_row(18'h01234); ex1_row(18'h0ABCD); ex1_row(18'h00F96); ex1_row(18'h20F96);
    // ---- Ex2 test table of the manual
    alu_row(3,4,0); alu_row(7,1,0); alu_row(9,8,0); alu_row(6,6,1); alu_row(3,5,1); alu_row(8,1,1);
    alu_row(4'hC,4'hA,2); alu_row(4'hC,4'hA,3); alu_row(4'hC,4'hA,4); alu_row(5,0,5); alu_row(9,0,6); alu_row(9,0,7);
    // ---- Ex3 trace (same order as the test table of the manual)
    $fdisplay(f, "H3,d,g,clk,rst_n,q_latch,q_dff_async,q_dff_sync");
    rs = 0; ex3_step; rs = 1; ex3_step;                       // reset
    g = 1; ex3_step; d = 1; ex3_step; d = 0; ex3_step; d = 1; ex3_step;   // transparent
    g = 0; ex3_step; d = 0; ex3_step; d = 1; ex3_step;        // hold
    mclk = 1; ex3_step; mclk = 0; ex3_step;                   // edge: FFs = 1
    d = 0; ex3_step; ex3_step;                                // no edge: FFs hold
    d = 1; mclk = 1; ex3_step; mclk = 0; ex3_step;
    rs = 0; ex3_step; ex3_step;                               // async clears now
    mclk = 1; ex3_step; mclk = 0; ex3_step;                   // sync clears at edge
    rs = 1; ex3_step; ex3_step;
    // ---- Ex4 / Ex5 traces, one line per clock
    $fdisplay(f, "H4,clk,tick,s0,co0,s1");
    $fdisplay(f, "H5,lfsr,kr");
    #3 rst_n = 1;
    for (i = 0; i < 60; i = i + 1) begin
      @(posedge clk); #1;
      $fdisplay(f, "W4,%0t,%0d,%b,%0d,%b,%0d", $time, i, tick, s0, c0, s1);
      if (i < 24) $fdisplay(f, "W5,%0t,%h,%b", $time, lq, kr);
    end
    $fclose(f);
    $finish;
  end
endmodule
