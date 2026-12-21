// ============================================================================
//  DSD Lab 3 - self-checking testbench for Experiments 1 - 5
//  Student: Van Thao Minh, ID: EEEEIU22097
//  Run (Icarus):  iverilog -g2005 -o tb_lab3.vvp rtl/lab3_common.v rtl/key_pulse.v
//                 rtl/lab3_ex1.v ... rtl/lab3_ex5.v tb/tb_lab3.v ; vvp tb_lab3.vvp
//  Prints PASS/FAIL per check and, at the end, RESULT <n> errors.
//  Lines starting with W1..W5 are traces used for the waveform figures.
//  The tick generators use small CLK_HZ values so that seconds become a few clocks.
// ============================================================================
`timescale 1ns/1ps
module tb_lab3;
  reg clk = 1'b0;
  always #10 clk = ~clk;                       // 50 MHz
  integer errors = 0, i, k, n;

  task check(input cond, input [8*96-1:0] msg);
    begin
      if (cond) $display("  PASS  %0s", msg);
      else begin $display("  FAIL  %0s  (t = %0t)", msg, $time); errors = errors + 1; end
    end
  endtask

  // ---------------------------------------------------------------- DUTs
  reg  [3:0] key1 = 4'hF, key2 = 4'hF, key3 = 4'hF, key4 = 4'hF, key5 = 4'hF;
  reg  [17:0] sw1 = 0, sw2 = 0, sw3 = 0, sw4 = 0, sw5 = 0;
  wire [17:0] ledr1, ledr2, ledr3, ledr4, ledr5;
  wire [8:0]  ledg1, ledg2, ledg3, ledg4, ledg5;
  wire [6:0]  h1[0:7], h2[0:7], h3[0:7], h4[0:7], h5[0:7];

  lab3_ex1 e1 (.CLOCK_50(clk), .KEY(key1), .SW(sw1), .LEDR(ledr1), .LEDG(ledg1),
               .HEX0(h1[0]), .HEX1(h1[1]), .HEX2(h1[2]), .HEX3(h1[3]),
               .HEX4(h1[4]), .HEX5(h1[5]), .HEX6(h1[6]), .HEX7(h1[7]));
  lab3_ex2 e2 (.CLOCK_50(clk), .KEY(key2), .SW(sw2), .LEDR(ledr2), .LEDG(ledg2),
               .HEX0(h2[0]), .HEX1(h2[1]), .HEX2(h2[2]), .HEX3(h2[3]),
               .HEX4(h2[4]), .HEX5(h2[5]), .HEX6(h2[6]), .HEX7(h2[7]));
  lab3_ex3 #(.CLK_HZ(20)) e3 (.CLOCK_50(clk), .KEY(key3), .SW(sw3), .LEDR(ledr3), .LEDG(ledg3),
               .HEX0(h3[0]), .HEX1(h3[1]), .HEX2(h3[2]), .HEX3(h3[3]),
               .HEX4(h3[4]), .HEX5(h3[5]), .HEX6(h3[6]), .HEX7(h3[7]));
  lab3_ex4 #(.CLK_HZ(16)) e4 (.CLOCK_50(clk), .KEY(key4), .SW(sw4), .LEDR(ledr4), .LEDG(ledg4),
               .HEX0(h4[0]), .HEX1(h4[1]), .HEX2(h4[2]), .HEX3(h4[3]),
               .HEX4(h4[4]), .HEX5(h4[5]), .HEX6(h4[6]), .HEX7(h4[7]));
  lab3_ex5 #(.CLK_HZ(8)) e5 (.CLOCK_50(clk), .KEY(key5), .SW(sw5), .LEDR(ledr5), .LEDG(ledg5),
               .HEX0(h5[0]), .HEX1(h5[1]), .HEX2(h5[2]), .HEX3(h5[3]),
               .HEX4(h5[4]), .HEX5(h5[5]), .HEX6(h5[6]), .HEX7(h5[7]));

  // ---------------------------------------------------------------- helpers
  task clocks(input integer c); begin repeat (c) @(posedge clk); #1; end endtask

  // 7-segment code -> printable character (for the scrolling message)
  function [7:0] seg2ch(input [6:0] s);
    case (s)
      7'b1111111: seg2ch = "_";  7'b0111111: seg2ch = "-";
      7'b0001001: seg2ch = "H";  7'b0000110: seg2ch = "E";  7'b1000111: seg2ch = "L";
      7'b1000000: seg2ch = "0";  7'b0100001: seg2ch = "d";  7'b0010010: seg2ch = "S";
      7'b0001000: seg2ch = "A";  7'b0000011: seg2ch = "b";  7'b0110000: seg2ch = "3";
      7'b1001111: seg2ch = "I";  7'b1000001: seg2ch = "U";  7'b0100100: seg2ch = "2";
      7'b0010000: seg2ch = "9";  7'b1111000: seg2ch = "7";  default:    seg2ch = "?";
    endcase
  endfunction

  // =================================================================== EX1
  integer pulses1 = 0, held_clocks = 0, wide = 0;
  reg     p_prev = 0;
  always @(posedge clk) begin
    if (e1.p_count) pulses1 = pulses1 + 1;
    if (e1.p_count && p_prev) wide = wide + 1;          // a pulse longer than one clock
    p_prev = e1.p_count;
  end
  task press1(input integer len);
    begin key1[1] = 1'b0; held_clocks = held_clocks + len; clocks(len); key1[1] = 1'b1; clocks(8); end
  endtask

  // =================================================================== EX2
  reg [10:0] bits     = 11'b1_0_1_1_0_1_1_1_0_1_1;     // bit 1 is the MSB
  reg [10:0] mealy_b  = 11'b0_0_0_1_0_0_1_0_0_0_1;     // Mealy z before the press
  reg [32:0] moore_s  = {3'd1,3'd2,3'd3,3'd4,3'd2,3'd3,3'd4,3'd1,3'd2,3'd3,3'd4};
  reg [21:0] mealy_s  = {2'd1,2'd2,2'd3,2'd1,2'd2,2'd3,2'd1,2'd1,2'd2,2'd3,2'd1};
  task step2(input integer idx);   // idx 0 = first bit
    reg x; reg [2:0] ms; reg [1:0] ys; reg zb;
    begin
      x  = bits[10-idx]; zb = mealy_b[10-idx];
      ms = moore_s[32-3*idx -: 3]; ys = mealy_s[21-2*idx -: 2];
      sw2[0] = x; clocks(2);
      if (ledg2[1] !== zb) begin errors = errors + 1; $display("  FAIL  EX2 bit %0d: Mealy z before = %b", idx+1, ledg2[1]); end
      key2[1] = 1'b0; clocks(6); key2[1] = 1'b1; clocks(4);
      $display("  bit %2d  x=%b | Mealy z before=%b | Moore st=%0d z=%b | Mealy st=%0d  (expected %b %0d %b %0d)",
               idx+1, x, zb, e2.st_moore, ledg2[0], e2.st_mealy, zb, ms, (ms == 3'd4), ys);
      if (e2.st_moore !== ms || ledg2[0] !== (ms == 3'd4) || e2.st_mealy !== ys) begin
        errors = errors + 1; $display("  FAIL  EX2 bit %0d", idx+1);
      end
    end
  endtask

  // =================================================================== EX3
  integer ticks_in = 0, cyc = 0;
  reg trace3 = 0, trace5 = 0;
  reg [2:0] st_prev3 = 0;
  reg [2:0] seq_st [0:31];
  integer   seq_len[0:31];
  integer   nseq = 0;
  integer   lamp_err = 0;
  always @(posedge clk) begin
    // safety: exactly one lamp per road, never green/yellow on both roads
    if (key3[3]) begin
      if (!((e3.ns == 3'b001) || (e3.ns == 3'b010) || (e3.ns == 3'b100))) lamp_err = lamp_err + 1;
      if (!((e3.ew == 3'b001) || (e3.ew == 3'b010) || (e3.ew == 3'b100))) lamp_err = lamp_err + 1;
      if ((e3.ns != 3'b100) && (e3.ew != 3'b100))                       lamp_err = lamp_err + 1;
    end
    if (e3.tick && key3[3]) begin
      ticks_in = ticks_in + 1;
      if (e3.last) begin                                   // phase ends at this tick
        if (nseq < 32) begin seq_st[nseq] = e3.st; seq_len[nseq] = ticks_in; end
        nseq = nseq + 1; ticks_in = 0;
      end
    end
  end
  // trace for the figure: one line per tick
  always @(posedge clk)
    if (e3.tick && trace3)
      $display("W3,%0d,%0d,%0d,%b,%b,%b", e3.st, e3.t, e3.req, e3.ns, e3.ew, e3.ped);

  // =================================================================== EX4
  integer gap4 = 0, last_step4 = 0, steps4 = 0;
  always @(posedge clk) if (e4.u_sc.step) begin steps4 = steps4 + 1; gap4 = $time/20 - last_step4; last_step4 = $time/20; end
  task show4;
    begin
      $display("W4,%0d,%0d,%s%s%s%s%s%s%s%s", steps4, e4.u_sc.addr,
               seg2ch(h4[7]), seg2ch(h4[6]), seg2ch(h4[5]), seg2ch(h4[4]),
               seg2ch(h4[3]), seg2ch(h4[2]), seg2ch(h4[1]), seg2ch(h4[0]));
    end
  endtask

  // =================================================================== EX5
  reg [7:0] play [0:63];
  integer   nplay = 0, collect = 0, write_len = 0, we_wide = 0;
  reg       we_prev = 0;
  always @(posedge clk) begin
    if (collect && e5.tick && e5.st == 2'd2) begin play[nplay] = e5.q; nplay = nplay + 1; end
    if (e5.we && we_prev) we_wide = we_wide + 1;
    we_prev = e5.we;
  end
  task press5(input integer b, input [7:0] data);    // b = key index
    begin sw5[7:0] = data; clocks(2); key5[b] = 1'b0; clocks(6); key5[b] = 1'b1; clocks(6); end
  endtask
  task play_check(input integer nw, input [8*16-1:0] words, input integer reps, input [8*40-1:0] msg);
    integer off, ok, j;
    begin
      nplay = 0; collect = 1;
      wait (nplay >= reps); collect = 0;
      ok = 0;
      for (off = 0; off < nw; off = off + 1) begin
        k = 1;
        for (j = 0; j < reps; j = j + 1)
          if (play[j] !== words[8*(nw-1-((j+off)%nw)) +: 8]) k = 0;
        if (k) ok = 1;
      end
      $write("  played:"); for (j = 0; j < reps; j = j + 1) $write(" %h", play[j]); $write("\n");
      check(ok, msg);
    end
  endtask
  always @(posedge clk)
    if (trace5)   // trace window for the figure
      $display("W5,%0d,%0d,%b,%0d,%0d,%h,%b", e5.st, e5.store, e5.we, e5.addr, e5.len, e5.q, e5.tick);

  // =================================================================== main
  initial begin
    $display("DSD Lab 3 - tb_lab3 - student: Van Thao Minh, ID: EEEEIU22097");
    $display("H3,st,t,req,ns,ew,ped");
    $display("H5,st,store,we,addr,len,q,tick");
    key1[3] = 0; key2[3] = 0; key3[3] = 0; key4[3] = 0; key5[3] = 0;
    clocks(3);
    key1[3] = 1; key2[3] = 1; key3[3] = 1; key4[3] = 1; key5[3] = 1;

    // ------------------------------------------------------------- EX1
    $display("== EX1 synchronizer + edge detector");
    clocks(4);
    check(e1.presses == 0 && e1.level_cnt == 0, "EX1 after reset: counters = 0");
    // trace of one press for the figure (clock by clock)
    $display("H1,key_n,s1,s2,s3,pulse,pressed,presses");
    fork
      begin key1[1] = 0; clocks(6); key1[1] = 1; clocks(6); held_clocks = held_clocks + 6; end
      begin repeat (14) begin @(negedge clk);
        $display("W1,%b,%b,%b,%b,%b,%b,%0d", key1[1], e1.kp1.s1, e1.kp1.s2, e1.kp1.s3, e1.p_count, e1.held, e1.presses); end end
    join
    press1(4); press1(30); press1(9); press1(120);       // short and long presses
    check(e1.presses == 5,           "EX1 five presses -> presses = 05 (independent of duration)");
    check(pulses1 == 5 && wide == 0, "EX1 exactly one one-clock pulse per press");
    check(e1.level_cnt == held_clocks, "EX1 level counter = number of clocks the key was held");
    $display("  level_cnt = %0d clocks held in total (presses = %0d)", e1.level_cnt, e1.presses);
    key1[0] = 0; clocks(6); key1[0] = 1; clocks(4);
    check(e1.presses == 0 && e1.level_cnt == 0, "EX1 KEY0 clears both counters");

    // ------------------------------------------------------------- EX2
    $display("== EX2 sequence detector 1011 (Moore / Mealy)");
    for (i = 0; i < 11; i = i + 1) step2(i);
    check(e2.hits == 8'd3,        "EX2 HEX5-4 = 03 detections");
    check(e2.history == 8'b1011_1011, "EX2 LEDR[7:0] = 1011 1011");

    // ------------------------------------------------------------- EX3
    $display("== EX3 traffic-light controller (CLK_HZ = 20: 1 s = 20 clocks)");
    key3[3] = 0; clocks(2); key3[3] = 1; nseq = 0; ticks_in = 0; clocks(2); trace3 = 1;
    check(e3.st == 0 && e3.t == 8, "EX3 after reset: state 0 (NS green), HEX0 = 8");
    wait (nseq == 6); clocks(1);
    $display("  phases: %0d(%0d s) %0d(%0d s) %0d(%0d s) %0d(%0d s) %0d(%0d s) %0d(%0d s)",
             seq_st[0], seq_len[0], seq_st[1], seq_len[1], seq_st[2], seq_len[2],
             seq_st[3], seq_len[3], seq_st[4], seq_len[4], seq_st[5], seq_len[5]);
    check(seq_st[0]==0 && seq_len[0]==8 && seq_st[1]==1 && seq_len[1]==2 && seq_st[2]==2 && seq_len[2]==1 &&
          seq_st[3]==3 && seq_len[3]==8 && seq_st[4]==4 && seq_len[4]==2 && seq_st[5]==5 && seq_len[5]==1,
          "EX3 full cycle 0-1-2-3-4-5 with 8, 2, 1, 8, 2, 1 s (22 s)");
    // pedestrian request when HEX0 shows 7 in state 0
    wait (e3.st == 0 && e3.t == 7); clocks(3);
    key3[1] = 0; clocks(6); key3[1] = 1; clocks(2);
    check(e3.req == 1, "EX3 KEY1 in NS green: request pending (LEDG4 on)");
    @(posedge e3.tick); clocks(1);
    check(e3.t == 2 && e3.st == 0, "EX3 at the next second HEX0 jumps from 7 to 2");
    wait (e3.st == 1); clocks(1);
    check(e3.req == 0, "EX3 yellow starts after 2 s, request cleared (LEDG4 off)");
    trace3 = 0;
    // request with only 2 s left in EW green: no shortening
    wait (e3.st == 3 && e3.t == 2); clocks(3);
    key3[1] = 0; clocks(6); key3[1] = 1;
    n = nseq;
    wait (e3.st == 4); clocks(1);
    check(seq_st[n] == 3 && seq_len[n] == 8, "EX3 KEY1 with 2 s left in EW green: no shortening (8 s)");
    // fast mode
    sw3[17] = 1; wait (e3.st == 0); n = nseq;
    wait (nseq == n + 6); clocks(1);
    check(seq_len[n]==8 && seq_len[n+1]==2 && seq_len[n+2]==1 && seq_len[n+3]==8 && seq_len[n+4]==2 && seq_len[n+5]==1,
          "EX3 SW17 = 1: same sequence ten times faster");
    check(lamp_err == 0, "EX3 every clock: one lamp per road, never green/yellow on both");
    sw3[17] = 0;

    // ------------------------------------------------------------- EX4
    $display("== EX4 ROM message scroller (CLK_HZ = 16: 1 char/s = 16 clocks)");
    key4[3] = 0; clocks(2); key4[3] = 1; clocks(1); steps4 = 0;
    check({h4[7],h4[6],h4[5],h4[4],h4[3],h4[2],h4[1],h4[0]} == {56{1'b1}}, "EX4 after reset all displays blank");
    $display("H4,step,addr,HEX7..HEX0");
    for (i = 0; i < 33; i = i + 1) begin @(posedge e4.u_sc.step); clocks(1); show4; end
    check(1, "EX4 message trace printed (W4 lines)");
    key4[3] = 0; clocks(2); key4[3] = 1; steps4 = 0;
    wait (steps4 == 5); clocks(1);
    check({h4[4],h4[3],h4[2],h4[1],h4[0]} == {7'b0001001,7'b0000110,7'b1000111,7'b1000111,7'b1000000},
          "EX4 after 5 characters HEX4-HEX0 = H E L L O");
    wait (steps4 == 31); clocks(1);
    check({h4[7],h4[6],h4[5],h4[4],h4[3],h4[2]} == {7'b0100100,7'b0100100,7'b1000000,7'b0010000,7'b1111000,7'b1111111} && e4.u_sc.addr == 0,
          "EX4 after 31 characters HEX7-3 = 2 2 0 9 7 (end of the ID), address wraps to 0");
    for (k = 0; k < 4; k = k + 1) begin
      sw4[1:0] = k; n = steps4; wait (steps4 == n + 3);
      $display("  SW[1:0] = %0d : %0d clocks between characters", k, gap4);
      check(gap4 == (16 >> k), "EX4 speed 1, 2, 4, 8 characters per second");
    end
    sw4[2] = 1; n = steps4; clocks(100);
    check(steps4 == n, "EX4 SW2 = 1 pauses the scrolling");
    sw4[2] = 0;

    // ------------------------------------------------------------- EX5
    $display("== EX5 RAM recorder (CLK_HZ = 8: 2 words/s = 4 clocks)");
    key5[3] = 0; clocks(2); key5[3] = 1; clocks(2);
    check(ledg5[0] == 1 && e5.len == 0 && e5.addr == 0, "EX5 after reset: REC, len = 00, addr = 0");
    trace5 = 1;
    press5(1, 8'h3C); press5(1, 8'hA5); press5(1, 8'h81);
    check(e5.len == 3 && e5.addr == 3, "EX5 three words stored: len = 03, address = 3");
    check(we_wide == 0, "EX5 we is high for exactly one clock per store");
    sw5[17] = 1; clocks(3);
    check(ledg5[1] == 1, "EX5 SW17 = 1: PLAY (LEDG1 on)");
    play_check(3, {8'h3C, 8'hA5, 8'h81}, 7, "EX5 playback 3C A5 81 3C ... in a loop");
    trace5 = 0;
    sw5[17] = 0; clocks(3); press5(1, 8'h0F); sw5[17] = 1; clocks(3);
    check(e5.len == 4, "EX5 one more word: len = 04");
    play_check(4, {8'h3C, 8'hA5, 8'h81, 8'h0F}, 9, "EX5 playback 3C A5 81 0F 3C ...");
    sw5[17] = 0; clocks(3);
    for (i = 0; i < 14; i = i + 1) press5(1, 8'h10 + i);
    check(e5.len == 16 && ledg5[2] == 1, "EX5 len = 16 (10 hex): LEDG2 full");
    press5(1, 8'hEE);
    check(e5.len == 16, "EX5 further KEY1 presses are ignored when full");
    press5(0, 8'h00);
    check(e5.len == 0 && e5.addr == 0, "EX5 KEY0 clears the memory (len = 00)");
    sw5[17] = 1; clocks(10);
    check(ledg5[0] == 1 && ledg5[1] == 0, "EX5 PLAY is not entered with an empty memory");
    // read-during-write: write 55 to address 0, which still holds 3C
    sw5[17] = 0; sw5[7:0] = 8'h55; clocks(2);
    key5[1] = 0; wait (e5.we == 1); @(posedge clk); #1;
    check(e5.q == 8'h3C, "EX5 read-first: during the write dout shows the OLD word 3C");
    @(posedge clk); #1; @(posedge clk); #1;
    key5[1] = 1; clocks(4);
    sw5[17] = 1; clocks(4); nplay = 0; collect = 1; wait (nplay >= 2); collect = 0;
    check(play[0] == 8'h55, "EX5 the new word 55 is read back");

    $display("RESULT %0d errors -> %0s", errors, (errors == 0) ? "PASS" : "FAIL");
    $finish;
  end

  initial begin #20_000_000; $display("TIMEOUT"); $display("RESULT timeout -> FAIL"); $finish; end
endmodule
