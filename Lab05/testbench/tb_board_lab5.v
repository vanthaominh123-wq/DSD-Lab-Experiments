// tb_board_lab5: the board test tables of the manual, run on lab8_top in simulation
//   (own addition - Van Thao Minh, EEEEIU22097)
//   Table 22: single step through memfile, LEDR11-0 (ALUControl + control signals) before every press
//   after the program: mem word 21, registers $2 $3 $4 $5 $7; then what the processor does after 0x44
//   Table 23: fib in run mode - memory words 10 and 15, $s0, instruction count when halted
//   with +define+EXP6 (exp6/ files, PROG1 = test_ext.dat): mem words 21 and 22 of test_ext
`timescale 1ns/1ps
module tb_board_lab5;
  reg         CLOCK_50 = 0;
  reg  [3:0]  KEY = 4'b1111;
  reg  [17:0] SW = 0;
  wire [17:0] LEDR;
  wire [8:0]  LEDG;
  wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7;
  integer errors = 0, i, k;
`ifdef EXP6
  lab8_top #(.PROG0("memfile.dat"), .PROG1("test_ext.dat"), .N_SLOW(8), .N_FAST(2)) dut
`elsif BONUS
  lab8_top #(.PROG0("memfile.dat"), .PROG1("bonus.dat"), .N_SLOW(8), .N_FAST(2)) dut
`else
  lab8_top #(.PROG0("memfile.dat"), .PROG1("fib.dat"), .N_SLOW(8), .N_FAST(2)) dut
`endif
    (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR), .LEDG(LEDG),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
  always #10 CLOCK_50 = ~CLOCK_50;
  // the 8 hex digits decoded back from the segments (what a person reads on HEX7..HEX0)
  function [3:0] dig(input [6:0] s);
    case (s)
      7'b1000000: dig = 0; 7'b1111001: dig = 1; 7'b0100100: dig = 2; 7'b0110000: dig = 3;
      7'b0011001: dig = 4; 7'b0010010: dig = 5; 7'b0000010: dig = 6; 7'b1111000: dig = 7;
      7'b0000000: dig = 8; 7'b0010000: dig = 9; 7'b0001000: dig = 10; 7'b0000011: dig = 11;
      7'b1000110: dig = 12; 7'b0100001: dig = 13; 7'b0000110: dig = 14; 7'b0001110: dig = 15;
      default: dig = 4'hx;
    endcase
  endfunction
  wire [31:0] hex = {dig(HEX7), dig(HEX6), dig(HEX5), dig(HEX4), dig(HEX3), dig(HEX2), dig(HEX1), dig(HEX0)};
  task press(input integer n); begin
    KEY[n] = 0; repeat (5) @(posedge CLOCK_50); KEY[n] = 1; repeat (5) @(posedge CLOCK_50);
  end endtask
  task check(input [8*44-1:0] what, input [31:0] got, input [31:0] exp); begin
    if (got !== exp) begin $display("ERROR %0s: HEX = %h, expected %h", what, got, exp); errors = errors + 1; end
    else             $display("ok    %0s: HEX = %h", what, got);
  end endtask
  task show(input [2:0] mode, input [5:0] word, input [4:0] r); begin
    @(negedge CLOCK_50); SW[15:13] = mode; SW[10:5] = word; SW[4:0] = r; #1;
  end endtask
  // Table 22: {PC, ALUControl, PCSrc Zero Jump Branch M2R MemW ALUSrc RegDst RegW}
  reg [7:0]  t_pc  [0:15];
  reg [11:0] t_led [0:15];
  initial begin
    t_pc[0]=8'h00; t_led[0]=12'b010_000000101;  t_pc[1]=8'h04; t_led[1]=12'b010_000000101;
    t_pc[2]=8'h08; t_led[2]=12'b010_000000101;  t_pc[3]=8'h0c; t_led[3]=12'b001_000000011;
    t_pc[4]=8'h10; t_led[4]=12'b000_000000011;  t_pc[5]=8'h14; t_led[5]=12'b010_000000011;
    t_pc[6]=8'h18; t_led[6]=12'b110_000100000;  t_pc[7]=8'h1c; t_led[7]=12'b111_010000011;
    t_pc[8]=8'h20; t_led[8]=12'b110_110100000;  t_pc[9]=8'h28; t_led[9]=12'b111_000000011;
    t_pc[10]=8'h2c; t_led[10]=12'b010_000000011; t_pc[11]=8'h30; t_led[11]=12'b110_000000011;
    t_pc[12]=8'h34; t_led[12]=12'b010_000001100; t_pc[13]=8'h38; t_led[13]=12'b010_000010101;
    t_pc[14]=8'h3c; t_led[14]=12'b010_011000000; t_pc[15]=8'h44; t_led[15]=12'b010_000001100;
  end
  initial begin
    $dumpfile("board_lab5.vcd"); $dumpvars(0, tb_board_lab5);
    SW[12] = 0; press(1);
`ifdef BONUS
    $display("--- bonus processor on the board: PROG1 = bonus.dat (lui, ori, andi, slti, jal, jr) ---");
    SW[12] = 1; press(1); SW[17] = 1; SW[16] = 1;
    for (i = 0; i < 4000 && !LEDG[7]; i = i + 1) @(posedge CLOCK_50);
    check("halted LED", {31'b0, LEDG[7]}, 1);
    SW[17] = 0;
    show(3'd4, 0, 5'd16); check("$s0 = R[16] (lui + ori)", hex, 32'h12345678);
    show(3'd4, 0, 5'd31); check("$ra = R[31] (second jal)", hex, 32'h34);
    show(3'd5, 6'd0, 0);  check("mem word 0 = sum(5)", hex, 32'hf);
    show(3'd5, 6'd1, 0);  check("mem word 1 = sum(10)", hex, 32'h37);
    show(3'd5, 6'd2, 0);  check("mem word 2 = $s0", hex, 32'h12345678);
    show(3'd5, 6'd3, 0);  check("mem word 3 = andi result", hex, 32'h5070);
    show(3'd5, 6'd4, 0);  check("mem word 4 = slti + slti", hex, 32'h2);
    SW[12] = 0; press(1); SW[17] = 1;
    for (i = 0; i < 2000 && !LEDG[0]; i = i + 1) @(posedge CLOCK_50);
    check("memfile PASS LED with the bonus processor", {31'b0, LEDG[0]}, 1);
`elsif EXP6
    $display("--- Experiment 6 on the board: PROG1 = test_ext.dat ---");
    SW[12] = 1; press(1); SW[17] = 1; SW[16] = 1;
    for (i = 0; i < 2000 && !LEDG[7]; i = i + 1) @(posedge CLOCK_50);
    check("halted LED", {31'b0, LEDG[7]}, 1);
    SW[17] = 0;
    show(3'd5, 6'd21, 0); check("mem word 21 (address 84)", hex, 32'hf);
    show(3'd5, 6'd22, 0); check("mem word 22 (address 88)", hex, 32'h80f1);
    show(3'd4, 0, 5'd8);  check("$t0 = R[8]", hex, 32'h8001);
    SW[12] = 0; press(1); SW[17] = 1;                       // regression on the board: memfile
    for (i = 0; i < 2000 && !LEDG[0]; i = i + 1) @(posedge CLOCK_50);
    check("memfile PASS LED with the exp6 processor", {31'b0, LEDG[0]}, 1);
`else
    $display("--- Table 22: single step through memfile (SW15-13 = 000 shows the PC) ---");
    for (k = 0; k < 16; k = k + 1) begin
      show(3'd0, 0, 0);
      if (hex !== {24'b0, t_pc[k]} || LEDR[11:0] !== t_led[k]) begin
        $display("ERROR step %2d: PC = %h LEDR11-9 = %b LEDR8-0 = %b, expected PC %h %b %b", k, hex,
                 LEDR[11:9], LEDR[8:0], t_pc[k], t_led[k][11:9], t_led[k][8:0]); errors = errors + 1;
      end else begin
        show(3'd1, 0, 0);
        $display("ok    step %2d: PC = %h instr = %h  LEDR11-9 = %b  LEDR8-0 = %b  LEDG2 RegW = %b LEDG1 MemW = %b",
                 k, t_pc[k], hex, LEDR[11:9], LEDR[8:0], LEDG[2], LEDG[1]);
      end
      press(0);
    end
    check("LEDG0 PASS after the last step", {31'b0, LEDG[0]}, 1);
    show(3'd5, 6'd21, 0); check("mem word 21 (address 84)", hex, 32'h7);
    show(3'd4, 0, 5'd2); check("R[2]", hex, 32'h7);
    show(3'd4, 0, 5'd3); check("R[3]", hex, 32'hc);
    show(3'd4, 0, 5'd4); check("R[4]", hex, 32'h1);
    show(3'd4, 0, 5'd5); check("R[5]", hex, 32'hb);
    show(3'd4, 0, 5'd7); check("R[7]", hex, 32'h7);
    show(3'd6, 0, 0);    check("instruction count", hex, 32'h10);
    $display("--- after 0x44: the empty words (0x00000000 = sll $0, $0, 0) ---");
    for (k = 16; k < 70; k = k + 1) begin
      show(3'd0, 0, 0);
      if (k == 16 || k == 17 || k == 62 || k == 63 || k == 64 || k == 65 || k == 69) begin
        show(3'd1, 0, 0);
        $display("info  step %2d: PC = %h instr = %h RegW = %b RegDst = %b MemW = %b ALUCtl = %b  regs of memfile kept ($2=7 $5=11 $7=7): %0d",
                 k, dut.pc, hex, LEDR[0], LEDR[1], LEDR[3], LEDR[11:9],
                 dut.cpu.dp.rf.rf[2] == 7 && dut.cpu.dp.rf.rf[7] == 7 && dut.cpu.dp.rf.rf[5] == 11);
      end
      press(0);
    end
    // ------------------------------------------------ Table 23: Fibonacci
    $display("--- Table 23: fib.dat (SW12 = 1), run mode ---");
    SW[12] = 1; press(1); SW[17] = 1; SW[16] = 0;
    for (i = 0; i < 40000 && !LEDG[7]; i = i + 1) @(posedge CLOCK_50);
    show(3'd6, 0, 0); check("count when LEDG7 (halted) lights", hex, 32'h76);
    repeat (40) @(posedge CLOCK_50);
    show(3'd6, 0, 0); $display("info  count a few ticks later = %h (j end keeps executing), LEDG7 = %b", hex, LEDG[7]);
    SW[17] = 0;
    show(3'd5, 6'd10, 0); check("mem word 10", hex, 32'h37);
    show(3'd5, 6'd15, 0); check("mem word 15", hex, 32'h262);
    show(3'd4, 0, 5'd16); check("$s0 = R[16]", hex, 32'h3db);
    for (k = 0; k < 16; k = k + 1) begin show(3'd5, k, 0); $display("info  fib mem word %2d = %h", k, hex); end
`endif
    $display("board tables: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
