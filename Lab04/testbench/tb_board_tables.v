// tb_board_tables: every row of the board test tables of the manual (Tables 4 - 18), simulated on the
//   ten board top levels.  The 7-segment outputs are decoded back to hex digits, so the whole path
//   switch -> module -> hex7seg -> HEX pins is checked.  Each top level has its own KEY and SW, so the
//   tests do not disturb each other.  Own addition - Van Thao Minh, EEEEIU22097
`timescale 1ns/1ps
module tb_board_tables;
  reg         CLOCK_50 = 0;
  reg  [3:0]  KEY [1:10];
  reg  [17:0] SW  [1:10];
  wire [17:0] LEDR [1:10];
  wire [8:0]  LEDG [1:10];
  wire [55:0] HEX  [1:10];              // {HEX7, ..., HEX0}
  integer errors = 0, k;
  always #10 CLOCK_50 = ~CLOCK_50;
`define TOP(N) lab4_e``N``_top e``N (.CLOCK_50(CLOCK_50), .KEY(KEY[N]), .SW(SW[N]), .LEDR(LEDR[N]), .LEDG(LEDG[N]), \
    .HEX7(HEX[N][55:49]), .HEX6(HEX[N][48:42]), .HEX5(HEX[N][41:35]), .HEX4(HEX[N][34:28]), \
    .HEX3(HEX[N][27:21]), .HEX2(HEX[N][20:14]), .HEX1(HEX[N][13:7]),  .HEX0(HEX[N][6:0]));
  `TOP(1) `TOP(2) `TOP(3) `TOP(4) `TOP(5) `TOP(6) `TOP(7) `TOP(8) `TOP(9) `TOP(10)
  defparam e3.tg.N = 4;  defparam e5.tg.N = 4;              // "1 second" = 4 clocks in simulation

  function [7:0] dig(input [6:0] s);                          // 7-segment (active low) -> ASCII hex digit
    case (s)
      7'b1000000: dig = "0"; 7'b1111001: dig = "1"; 7'b0100100: dig = "2"; 7'b0110000: dig = "3";
      7'b0011001: dig = "4"; 7'b0010010: dig = "5"; 7'b0000010: dig = "6"; 7'b1111000: dig = "7";
      7'b0000000: dig = "8"; 7'b0010000: dig = "9"; 7'b0001000: dig = "A"; 7'b0000011: dig = "B";
      7'b1000110: dig = "C"; 7'b0100001: dig = "D"; 7'b0000110: dig = "E"; 7'b0001110: dig = "F";
      7'b1111111: dig = " "; default:    dig = "?";
    endcase
  endfunction
  function [63:0] hexs(input [55:0] h);                       // HEX7 ... HEX0 as an 8-character string
    integer i;
    for (i = 0; i < 8; i = i + 1) hexs[8*i +: 8] = dig(h[7*i +: 7]);
  endfunction

  task press(input integer n, input integer key); begin
    KEY[n][key] = 0; repeat (5) @(posedge CLOCK_50); KEY[n][key] = 1; repeat (5) @(posedge CLOCK_50); end
  endtask
  // compare a string seen on the displays (or part of it) with the expected text from the manual
  task row(input [8*8-1:0] tab, input integer r, input [8*44-1:0] action, input [63:0] got, input [63:0] exp); begin
    if (got !== exp) begin errors = errors + 1;
      $display("%0s row %0d | %0s | expected %0s | simulated %0s  <-- ERROR", tab, r, action, exp, got); end
    else $display("%0s row %0d | %0s | expected %0s | simulated %0s  ok", tab, r, action, exp, got);
  end endtask
  function [63:0] h74(input [55:0] h); begin h74 = hexs(h); h74 = {32'h20202020, h74[63:32]}; end endfunction
  function [63:0] h30(input [55:0] h); begin h30 = hexs(h); h30 = {32'h20202020, h30[31:0]}; end endfunction

  initial begin
    for (k = 1; k <= 10; k = k + 1) begin KEY[k] = 4'b1111; SW[k] = 0; end
    $display("Board test tables of the manual, simulated - student: Van Thao Minh, ID: EEEEIU22097");
    repeat (3) @(posedge CLOCK_50);
    // ---------------- Table 4: Experiment 1, PC register
    press(1, 1);                                  row("T4 E1", 1, "press KEY1 (reset)", hexs(HEX[1]), "00000000");
    SW[1] = 18'h00400; repeat (4) @(posedge CLOCK_50); row("T4 E1", 2, "SW = 0x00400, no KEY0", hexs(HEX[1]), "00000000");
    press(1, 0);                                  row("T4 E1", 3, "press KEY0", hexs(HEX[1]), "00000400");
    SW[1] = 18'h3FFFF; repeat (4) @(posedge CLOCK_50); row("T4 E1", 4, "SW = 0x3FFFF, wait", hexs(HEX[1]), "00000400");
    press(1, 0);                                  row("T4 E1", 5, "press KEY0", hexs(HEX[1]), "0003FFFF");
    KEY[1][0] = 0; repeat (200) @(posedge CLOCK_50);
    row("T4 E1", 6, "hold KEY0 (200 clocks): LEDG0 on", {hexs(HEX[1])}, LEDG[1][0] ? "0003FFFF" : "LEDG0=0!");
    KEY[1][0] = 1; repeat (5) @(posedge CLOCK_50);
    press(1, 1);                                  row("T4 E1", 7, "press KEY1", hexs(HEX[1]), "00000000");
    // ---------------- Table 5: Experiment 2, adder (SW15-8 = a, SW7-0 = b)
    SW[2] = {2'b00, 8'd5, 8'd7};       #1 row("T5 E2", 1, "5 + 7 = 12 (SW17 = 0)", hexs(HEX[2]), "0507000C");
    SW[2][17] = 1;                     #1 row("T5 E2", 1, "5 + 7 = 12 (SW17 = 1)", hexs(HEX[2]), "05070000");
    SW[2] = {2'b00, 8'd127, 8'd1};     #1 row("T5 E2", 2, "127 + 1 = 128 (SW17 = 0)", hexs(HEX[2]), "7F010080");
    SW[2][17] = 1;                     #1 row("T5 E2", 2, "127 + 1 = 128 (SW17 = 1)", hexs(HEX[2]), "7F010000");
    SW[2] = {2'b00, 8'hFF, 8'd1};      #1 row("T5 E2", 3, "-1 + 1 = 0 (SW17 = 0)", hexs(HEX[2]), "FF010000");
    SW[2][17] = 1;                     #1 row("T5 E2", 3, "-1 + 1 = 0 (SW17 = 1)", hexs(HEX[2]), "FF010000");
    SW[2] = {2'b00, 8'h80, 8'hFF};     #1 row("T5 E2", 4, "-128 + -1 = -129 (SW17 = 0)", hexs(HEX[2]), "80FFFF7F");
    SW[2][17] = 1;                     #1 row("T5 E2", 4, "-128 + -1 = -129 (SW17 = 1)", hexs(HEX[2]), "80FFFFFF");
    SW[2] = {2'b00, 8'd100, 8'd100};   #1 row("T5 E2", 5, "100 + 100 = 200 (SW17 = 0)", hexs(HEX[2]), "646400C8");
    SW[2][17] = 1;                     #1 row("T5 E2", 5, "100 + 100 = 200 (SW17 = 1)", hexs(HEX[2]), "64640000");
    SW[2] = {2'b00, 8'hCE, 8'd20};     #1 row("T5 E2", 6, "-50 + 20 = -30 (SW17 = 0)", hexs(HEX[2]), "CE14FFE2");
    SW[2][17] = 1;                     #1 row("T5 E2", 6, "-50 + 20 = -30 (SW17 = 1)", hexs(HEX[2]), "CE14FFFF");
    // ---------------- Table 6: Experiment 3, PC = PC + 4
    SW[3] = 0; press(3, 1);            row("T6 E3", 1, "SW17 = 0, press KEY1", hexs(HEX[3]), "00000004");
    press(3, 0);                       row("T6 E3", 2, "press KEY0", hexs(HEX[3]), "00040008");
    press(3, 0); press(3, 0); press(3, 0); row("T6 E3", 3, "press KEY0 three times", hexs(HEX[3]), "00100014");
    @(negedge CLOCK_50); SW[3][17] = 1; repeat (10) begin wait (e3.tick); @(posedge CLOCK_50); #1; end SW[3][17] = 0;   // exactly 10 one-second ticks
                                       row("T6 E3", 4, "SW17 = 1 for 10 ticks (10 s), then 0", hexs(HEX[3]), "0038003C");
    press(3, 1);                       row("T6 E3", 5, "press KEY1", hexs(HEX[3]), "00000004");
    // ---------------- Table 9: Experiment 4, instruction memory
    SW[4] = 6'd0;  #1 row("T9 E4", 1, "SW5-0 = 000000 (0x00)", hexs(HEX[4]), "20080020");
    SW[4] = 6'd1;  #1 row("T9 E4", 2, "SW5-0 = 000001 (0x04)", hexs(HEX[4]), "20090037");
    SW[4] = 6'd2;  #1 row("T9 E4", 3, "SW5-0 = 000010 (0x08)", hexs(HEX[4]), "01098024");
    SW[4] = 6'd4;  #1 row("T9 E4", 4, "SW5-0 = 000100 (0x10)", hexs(HEX[4]), "AC100004");
    SW[4] = 6'd8;  #1 row("T9 E4", 5, "SW5-0 = 001000 (0x20)", hexs(HEX[4]), "12320009");
    SW[4] = 6'd10; #1 row("T9 E4", 6, "SW5-0 = 001010 (0x28)", hexs(HEX[4]), "32320048");
    SW[4] = 6'd14; #1 row("T9 E4", 7, "SW5-0 = 001110 (0x38)", hexs(HEX[4]), "0251A02A");
    SW[4] = 6'd17; #1 row("T9 E4", 8, "SW5-0 = 010001 (0x44)", hexs(HEX[4]), "0800000E");
    SW[4] = 6'd31; #1 row("T9 E4", 9, "SW5-0 = 011111 (0x7C)", hexs(HEX[4]), "0800001F");
    SW[4] = 6'd40; #1 row("T9 E4", 10, "SW5-0 = 101000 (0xA0)", hexs(HEX[4]), "00000000");
    // ---------------- Table 11: Experiment 5, instruction fetch
    SW[5] = 0; press(5, 1);
    row("T11 E5", 1, "press KEY1 (HEX)", hexs(HEX[5]), "20080020");
    row("T11 E5", 1, "press KEY1 (LEDR7-0, binary as hex)", {48'h202020202020, (LEDR[5][7:0] == 8'h00) ? "00" : "??"}, "      00");
    press(5, 0); press(5, 0); press(5, 0); press(5, 0);
    row("T11 E5", 2, "press KEY0 four times", hexs(HEX[5]), "AC100004");
    row("T11 E5", 2, "LEDR7-0 = 00010000", {48'h202020202020, (LEDR[5][7:0] == 8'b00010000) ? "10" : "??"}, "      10");
    SW[5][16] = 1; #1 row("T11 E5", 3, "SW16 = 1 (shows pc)", hexs(HEX[5]), "00000010");
    SW[5][16] = 0; repeat (4) press(5, 0);
    row("T11 E5", 4, "SW16 = 0, step to pc = 0x20", hexs(HEX[5]), "12320009");
    press(5, 0); SW[5][16] = 1; #1 row("T11 E5", 5, "one more step: pc = 0x24 (no branch)", hexs(HEX[5]), "00000024");
    SW[5][16] = 0; SW[5][17] = 1;
    wait (e5.pc == 32'h100); @(negedge CLOCK_50); SW[5][17] = 0; repeat (2) @(posedge CLOCK_50);
    row("T11 E5", 6, "run until pc = 0x100: instr", hexs(HEX[5]), "20080020");
    SW[5][16] = 1; #1 row("T11 E5", 6, "run until pc = 0x100: pc", hexs(HEX[5]), "00000100");
    // ---------------- Table 13: Experiment 6, sign extension / shift / mux
    SW[6] = 18'h00005; #1 row("T13 E6", 1, "0005, SW17 = 0", hexs(HEX[6]), "00000005");
    SW[6][17] = 1;     #1 row("T13 E6", 1, "0005, SW17 = 1", hexs(HEX[6]), "00000014");
    SW[6] = 18'h00044; #1 row("T13 E6", 2, "0044, SW17 = 0", hexs(HEX[6]), "00000044");
    SW[6][17] = 1;     #1 row("T13 E6", 2, "0044, SW17 = 1", hexs(HEX[6]), "00000110");
    SW[6] = 18'h07FFF; #1 row("T13 E6", 3, "7FFF, SW17 = 0", hexs(HEX[6]), "00007FFF");
    SW[6][17] = 1;     #1 row("T13 E6", 3, "7FFF, SW17 = 1", hexs(HEX[6]), "0001FFFC");
    SW[6] = 18'h08000; #1 row("T13 E6", 4, "8000, SW17 = 0", hexs(HEX[6]), "FFFF8000");
    SW[6][17] = 1;     #1 row("T13 E6", 4, "8000, SW17 = 1", hexs(HEX[6]), "FFFE0000");
    SW[6] = 18'h0FFF7; #1 row("T13 E6", 5, "FFF7, SW17 = 0", hexs(HEX[6]), "FFFFFFF7");
    SW[6][17] = 1;     #1 row("T13 E6", 5, "FFF7, SW17 = 1", hexs(HEX[6]), "FFFFFFDC");
    SW[6] = 18'h00009; #1 row("T13 E6", 6, "0009, SW17 = 0", hexs(HEX[6]), "00000009");
    SW[6][17] = 1;     #1 row("T13 E6", 6, "0009, SW17 = 1", hexs(HEX[6]), "00000024");
    // ---------------- Table 14: Experiment 7, register file (SW17-13 = A, SW12-8 = B, SW7-0 = data)
    SW[7] = 18'h02007; press(7, 0); row("T14 E7", 1, "A=1 B=0 data 07, KEY0", hexs(HEX[7]), "00070000");
    SW[7] = 18'h04008; press(7, 0); row("T14 E7", 2, "A=2 B=0 data 08, KEY0", hexs(HEX[7]), "00080000");
    SW[7] = 18'h06009; press(7, 0); row("T14 E7", 3, "A=3 B=0 data 09, KEY0", hexs(HEX[7]), "00090000");
    SW[7] = 18'h0800A; press(7, 0); row("T14 E7", 4, "A=4 B=0 data 0A, KEY0", hexs(HEX[7]), "000A0000");
    SW[7] = 18'h0A00B; press(7, 0); row("T14 E7", 5, "A=5 B=0 data 0B, KEY0", hexs(HEX[7]), "000B0000");
    SW[7] = 18'h02500; #1           row("T14 E7", 6, "A=1 B=5, no key", hexs(HEX[7]), "0007000B");
    SW[7] = 18'h06400; #1           row("T14 E7", 7, "A=3 B=4, no key", hexs(HEX[7]), "0009000A");
    SW[7] = 18'h0A500; #1           row("T14 E7", 8, "A=5 B=5, no key", hexs(HEX[7]), "000B000B");
    SW[7] = 18'h003FF; press(7, 0); row("T14 E7", 9, "A=0 B=3 data FF, KEY0", hexs(HEX[7]), "00000009");
    SW[7] = 18'h3E15A; press(7, 0); row("T14 E7", 10, "A=31 B=1 data 5A, KEY0", hexs(HEX[7]), "005A0007");
    // ---------------- Table 16: Experiment 8, ALU (SW17-15 = ALUControl, a = SW13-7, b = SW6-0)
    SW[8] = {3'b010, 1'b0, 7'd8, 7'd2};         #1 row("T16 E8", 1, "add 8, 2", hexs(HEX[8]), LEDG[8][0] ? "zero=1!!" : "0000000A");
    SW[8] = {3'b110, 1'b0, 7'd8, 7'd2};         #1 row("T16 E8", 2, "sub 8, 2", hexs(HEX[8]), LEDG[8][0] ? "zero=1!!" : "00000006");
    SW[8] = {3'b000, 1'b0, 7'd8, 7'd2};         #1 row("T16 E8", 3, "and 8, 2 (zero = 1)", hexs(HEX[8]), LEDG[8][0] ? "00000000" : "zero=0!!");
    SW[8] = {3'b001, 1'b0, 7'd8, 7'd2};         #1 row("T16 E8", 4, "or 8, 2", hexs(HEX[8]), LEDG[8][0] ? "zero=1!!" : "0000000A");
    SW[8] = {3'b111, 1'b0, 7'd8, 7'd2};         #1 row("T16 E8", 5, "slt 8, 2 (zero = 1)", hexs(HEX[8]), LEDG[8][0] ? "00000000" : "zero=0!!");
    SW[8] = {3'b111, 1'b0, 7'd2, 7'd8};         #1 row("T16 E8", 6, "slt 2, 8", hexs(HEX[8]), LEDG[8][0] ? "zero=1!!" : "00000001");
    SW[8] = {3'b110, 1'b0, 7'd8, 7'd8};         #1 row("T16 E8", 7, "sub 8, 8 (zero = 1)", hexs(HEX[8]), LEDG[8][0] ? "00000000" : "zero=0!!");
    SW[8] = {3'b111, 1'b0, 7'b1111011, 7'd3};   #1 row("T16 E8", 8, "slt -5, 3", hexs(HEX[8]), LEDG[8][0] ? "zero=1!!" : "00000001");
    SW[8] = {3'b111, 1'b0, 7'd3, 7'b1111011};   #1 row("T16 E8", 9, "slt 3, -5 (zero = 1)", hexs(HEX[8]), LEDG[8][0] ? "00000000" : "zero=0!!");
    SW[8] = {3'b010, 1'b0, 7'd63, 7'd63};       #1 row("T16 E8", 10, "add 63, 63", hexs(HEX[8]), LEDG[8][0] ? "zero=1!!" : "0000007E");
    SW[8] = {3'b110, 1'b0, 7'b1000000, 7'd63};  #1 row("T16 E8", 11, "sub -64, 63", hexs(HEX[8]), LEDG[8][0] ? "zero=1!!" : "FFFFFF81");
    // ---------------- Table 17: Experiment 9, data memory (SW17 = we, SW13-8 = word, SW7-0 = data)
    SW[9] = {1'b0, 3'b0, 6'd1, 8'h00}; #1       row("T17 E9", 1, "word 1, no key", hexs(HEX[9]), "00000000");
    SW[9] = {1'b1, 3'b0, 6'd1, 8'h37}; press(9, 0); row("T17 E9", 2, "SW17=1 word 1 data 37, KEY0", hexs(HEX[9]), "00000037");
    SW[9] = {1'b1, 3'b0, 6'd2, 8'h20}; press(9, 0); row("T17 E9", 3, "SW17=1 word 2 data 20, KEY0", hexs(HEX[9]), "00000020");
    SW[9] = {1'b0, 3'b0, 6'd1, 8'h99}; press(9, 0); row("T17 E9", 4, "SW17=0 word 1 data 99, KEY0", hexs(HEX[9]), "00000037");
    SW[9] = {1'b1, 3'b0, 6'd63, 8'hAB}; press(9, 0); row("T17 E9", 5, "SW17=1 word 63 data AB, KEY0", hexs(HEX[9]), "000000AB");
    SW[9] = {1'b0, 3'b0, 6'd2, 8'h00}; #1       row("T17 E9", 6, "word 2, no key", hexs(HEX[9]), "00000020");
    // ---------------- Table 18: Experiment 10, register file + ALU
    SW[10] = 18'h02020; press(10, 2);  row("T18 E10", 1, "li $t0, 32 (KEY2): HEX7-4", h74(HEX[10]), "    0020");
    SW[10] = 18'h02437; press(10, 2);  row("T18 E10", 2, "li $t1, 55 (KEY2): HEX7-4", h74(HEX[10]), "    0037");
    SW[10] = 18'h04109; #1 row("T18 E10", 3, "and $s0,$t0,$t1 before: HEX3-0", h30(HEX[10]), "    0020");
    press(10, 0);          row("T18 E10", 3, "and $s0,$t0,$t1 after: HEX7-4", h74(HEX[10]), LEDG[10][0] ? "zero=1!!" : "    0020");
    SW[10] = 18'h0C109; #1 row("T18 E10", 4, "or  $s0,$t0,$t1 before: HEX3-0", h30(HEX[10]), "    0037");
    press(10, 0);          row("T18 E10", 4, "or  $s0,$t0,$t1 after: HEX7-4", h74(HEX[10]), LEDG[10][0] ? "zero=1!!" : "    0037");
    SW[10] = 18'h14509; #1 row("T18 E10", 5, "add $s1,$t0,$t1 before: HEX3-0", h30(HEX[10]), "    0057");
    press(10, 0);          row("T18 E10", 5, "add $s1,$t0,$t1 after: HEX7-4", h74(HEX[10]), LEDG[10][0] ? "zero=1!!" : "    0057");
    SW[10] = 18'h34909; #1 row("T18 E10", 6, "sub $s2,$t0,$t1 before: HEX3-0", h30(HEX[10]), "    FFE9");
    press(10, 0);          row("T18 E10", 6, "sub $s2,$t0,$t1 after: HEX7-4", h74(HEX[10]), LEDG[10][0] ? "zero=1!!" : "    FFE9");
    SW[10] = 18'h3D251; #1 row("T18 E10", 7, "slt $s4,$s2,$s1 before: HEX3-0", h30(HEX[10]), "    0001");
    press(10, 0);          row("T18 E10", 7, "slt $s4,$s2,$s1 after: HEX7-4", h74(HEX[10]), LEDG[10][0] ? "zero=1!!" : "    0001");
    SW[10] = 18'h3D232; #1 row("T18 E10", 8, "slt $s4,$s1,$s2 before: HEX3-0", h30(HEX[10]), "    0000");
    press(10, 0);          row("T18 E10", 8, "slt $s4,$s1,$s2 after: HEX7-4 (LEDG0=1)", h74(HEX[10]), LEDG[10][0] ? "    0000" : "zero=0!!");
    SW[10] = 18'h10109; #1 row("T18 E10", 9, "add $zero,$t0,$t1 before: HEX3-0", h30(HEX[10]), "    0057");
    press(10, 0);          row("T18 E10", 9, "add $zero,$t0,$t1 after: HEX7-4", h74(HEX[10]), LEDG[10][0] ? "zero=1!!" : "    0000");
    $display("board tables: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
