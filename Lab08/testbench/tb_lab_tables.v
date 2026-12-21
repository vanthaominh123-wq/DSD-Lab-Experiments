`timescale 1ns/1ps
// tb_lab_tables: own testbench (Lab 8 report) - the board tables of Lab Exercises 0, 1, 2, 3 and 5 on the
//   DE2-115 top top_de2_115_lab (one instance per LAB parameter); the digits HEX3..0 are decoded back
//   to a number, LEDR9..0 compared; the expected values were computed by hand from the instruction
//   definitions (Tables H2.1, 3.1, H5.1/H5.2 of the report), not taken from the RTL
module tb_lab_tables;
  reg         CLOCK_50 = 0;
  reg  [3:0]  KEY = 4'b1111;
  reg  [17:0] SW = 0;
  wire [17:0] LEDR [0:4];
  wire [8:0]  LEDG [0:4];
  wire [6:0]  H [0:4][0:7];
  integer     errors = 0, rows = 0;
  always #10 CLOCK_50 = ~CLOCK_50;

  genvar g;
  generate for (g = 0; g < 5; g = g + 1) begin : inst
    top_de2_115_lab #(.LAB(g == 4 ? 5 : g))
      u (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR[g]), .LEDG(LEDG[g]),
         .HEX0(H[g][0]), .HEX1(H[g][1]), .HEX2(H[g][2]), .HEX3(H[g][3]),
         .HEX4(H[g][4]), .HEX5(H[g][5]), .HEX6(H[g][6]), .HEX7(H[g][7]));
  end endgenerate

  function [3:0] s2h(input [6:0] s);
    case (s)
      7'b1000000: s2h = 0;  7'b1111001: s2h = 1;  7'b0100100: s2h = 2;  7'b0110000: s2h = 3;
      7'b0011001: s2h = 4;  7'b0010010: s2h = 5;  7'b0000010: s2h = 6;  7'b1111000: s2h = 7;
      7'b0000000: s2h = 8;  7'b0010000: s2h = 9;  7'b0001000: s2h = 10; 7'b0000011: s2h = 11;
      7'b1000110: s2h = 12; 7'b0100001: s2h = 13; 7'b0000110: s2h = 14; 7'b0001110: s2h = 15;
      default:    s2h = 4'hx;
    endcase
  endfunction
  // check instance i: digits and LEDR9..0 (ledmask selects the LEDs that are compared)
  task row(input integer i, input [8*40-1:0] what, input [15:0] dig, input [9:0] led, input [9:0] ledmask);
    reg [15:0] d;
    begin
      #1 d = {s2h(H[i][3]), s2h(H[i][2]), s2h(H[i][1]), s2h(H[i][0])};
      rows = rows + 1;
      if (d !== dig || (LEDR[i][9:0] & ledmask) !== (led & ledmask) || {H[i][7], H[i][6], H[i][5], H[i][4]} !== {28{1'b1}}) begin
        errors = errors + 1;
        $display("ERROR %0s: digits %h LEDR %b, expected %h %b", what, d, LEDR[i][9:0], dig, led);
      end else $display("ok  %-40s digits %h  LEDR9..0 %b", what, d, LEDR[i][9:0]);
    end
  endtask
  task press(input integer key);
    begin KEY[key] = 0; repeat ((1 << 19) + 8) @(posedge CLOCK_50); KEY[key] = 1; repeat ((1 << 19) + 8) @(posedge CLOCK_50); end
  endtask

  integer k;
  reg [15:0] imm [0:9]; reg [1:0] isrc [0:9]; reg [8*16-1:0] nm [0:9];
  reg [8:0] ctl [0:13]; reg [2:0] alc [0:13];
  initial begin
    // ---- LAB 0
    $display("--- LAB 0: switches -> LEDR and digits");
    SW[9:0] = 10'b0000001010; row(0, "SW = 00 0000 1010", 16'h000A, 10'b0000001010, 10'h3FF);
    SW[9:0] = 10'b1111111111; row(0, "SW = 11 1111 1111", 16'h03FF, 10'b1111111111, 10'h3FF);
    // ---- LAB 1 (debounce of 2^19 clocks as on the board)
    $display("--- LAB 1: d = SW5..0, en = SW8, clear = SW9; digits {d, flopenrc}, LEDR7..0 = floprc");
    press(0);
    SW[9:0] = {1'b0, 1'b1, 2'b00, 6'h03}; press(1); row(1, "en=1 clr=0 d=03, STEP (load)", 16'h0303, {1'b1, 1'b0, 8'h03}, 10'h3FF);
    SW[9:0] = {1'b0, 1'b0, 2'b00, 6'h05}; press(1); row(1, "en=0 clr=0 d=05, STEP (stall)", 16'h0503, {1'b0, 1'b0, 8'h05}, 10'h3FF);
    SW[9:0] = {1'b1, 1'b0, 2'b00, 6'h05}; press(1); row(1, "en=0 clr=1 d=05, STEP (flush wins)", 16'h0500, {1'b0, 1'b1, 8'h00}, 10'h3FF);
    SW[9:0] = {1'b0, 1'b1, 2'b00, 6'h3C}; press(1); row(1, "en=1 clr=0 d=3C, STEP (load)", 16'h3C3C, {1'b1, 1'b0, 8'h3C}, 10'h3FF);
    press(0); row(1, "KEY0 reset", 16'h3C00, {1'b1, 1'b0, 8'h00}, 10'h3FF);
    // ---- LAB 2: Table H2.1
    $display("--- LAB 2: SW5..2 = instruction, SW1..0 = ImmSrc; digits ImmExt[15:0], LEDR9 = sign");
    nm[0] = "addi x2,x0,5";  isrc[0] = 0; imm[0] = 16'h0005;  nm[1] = "addi x7,x3,-9"; isrc[1] = 0; imm[1] = 16'hFFF7;
    nm[2] = "lw x2,96(x0)";  isrc[2] = 0; imm[2] = 16'h0060;  nm[3] = "sw x7,84(x3)";  isrc[3] = 1; imm[3] = 16'h0054;
    nm[4] = "sw x2,0x20(x3)"; isrc[4] = 1; imm[4] = 16'h0020; nm[5] = "beq x5,x7,+48"; isrc[5] = 2; imm[5] = 16'h0030;
    nm[6] = "beq x4,x0,+8";  isrc[6] = 2; imm[6] = 16'h0008;  nm[7] = "beq x2,x2,-4";  isrc[7] = 2; imm[7] = 16'hFFFC;
    nm[8] = "jal x3,+8";     isrc[8] = 3; imm[8] = 16'h0008;  nm[9] = "jal x1,-8";     isrc[9] = 3; imm[9] = 16'hFFF8;
    for (k = 0; k < 10; k = k + 1) begin
      SW[9:0] = {4'b0, k[3:0], isrc[k]}; row(2, nm[k], imm[k], {imm[k][15], 9'b0}, 10'h3FF);
    end
    SW[9:0] = {4'b0, 4'd7, 2'b00}; row(2, "beq x2,x2,-4 with ImmSrc 00 (wrong)", 16'hFFE2, 10'b1000000000, 10'h3FF);
    // ---- LAB 3: Table 3.1
    $display("--- LAB 3: a = SW2..0, b = SW5..3 (signed), ALUControl = SW8..6; LEDR9 = zero");
    SW[9:0] = {1'b0, 3'b000, 3'b010, 3'b011}; row(3, "000  3 + 2", 16'h0005, 10'b0000000101, 10'h3FF);
    SW[9:0] = {1'b0, 3'b001, 3'b011, 3'b011}; row(3, "001  3 - 3", 16'h0000, 10'b1000000000, 10'h3FF);
    SW[9:0] = {1'b0, 3'b001, 3'b011, 3'b001}; row(3, "001  1 - 3", 16'hFFFE, 10'b0000000110, 10'h3FF);
    SW[9:0] = {1'b0, 3'b101, 3'b001, 3'b100}; row(3, "101  -4 < 1 (slt)", 16'h0001, 10'b0000000001, 10'h3FF);
    SW[9:0] = {1'b0, 3'b101, 3'b100, 3'b001}; row(3, "101  1 < -4 (slt)", 16'h0000, 10'b1000000000, 10'h3FF);
    SW[9:0] = {1'b0, 3'b010, 3'b110, 3'b011}; row(3, "010  3 & -2", 16'h0002, 10'b0000000010, 10'h3FF);
    SW[9:0] = {1'b0, 3'b011, 3'b010, 3'b101}; row(3, "011  -3 | 2", 16'hFFFF, 10'b0000000111, 10'h3FF);
    // ---- LAB 5: Tables H5.1 / H5.2; ctl = {RegWrite, ImmSrc, ALUSrc, MemWrite, ResultSrc, Branch, Jump}
    $display("--- LAB 5: SW3..0 = instruction; LEDR9..1 = RegW ImmSrc ALUSrc MemW ResSrc Br J; digits {n,0,0,ALUControl}");
    ctl[0]  = 9'b1_00_1_0_01_0_0; alc[0]  = 3'b000;  ctl[1]  = 9'b0_01_1_1_00_0_0; alc[1]  = 3'b000;   // lw sw
    ctl[2]  = 9'b1_00_0_0_00_0_0; alc[2]  = 3'b000;  ctl[3]  = 9'b1_00_0_0_00_0_0; alc[3]  = 3'b001;   // add sub
    ctl[4]  = 9'b1_00_0_0_00_0_0; alc[4]  = 3'b010;  ctl[5]  = 9'b1_00_0_0_00_0_0; alc[5]  = 3'b011;   // and or
    ctl[6]  = 9'b1_00_0_0_00_0_0; alc[6]  = 3'b101;  ctl[7]  = 9'b0_10_0_0_00_1_0; alc[7]  = 3'b001;   // slt beq
    ctl[8]  = 9'b1_00_1_0_00_0_0; alc[8]  = 3'b000;  ctl[9]  = 9'b1_00_1_0_00_0_0; alc[9]  = 3'b010;   // addi andi
    ctl[10] = 9'b1_00_1_0_00_0_0; alc[10] = 3'b011;  ctl[11] = 9'b1_00_1_0_00_0_0; alc[11] = 3'b101;   // ori slti
    ctl[12] = 9'b1_11_0_0_10_0_1; alc[12] = 3'b000;  ctl[13] = 9'b0_00_0_0_00_0_0; alc[13] = 3'b000;   // jal bubble
    for (k = 0; k < 14; k = k + 1) begin
      SW[9:0] = {6'b0, k[3:0]}; row(4, k == 13 ? "bubble (op 0000000)" : "instruction", {k[3:0], 9'b0, alc[k]}, {ctl[k], 1'b0}, 10'h3FF);
    end
    $display("lab tables: %0d rows, %0d errors -> %s", rows, errors, errors == 0 ? "PASS" : "FAIL");
    $finish;
  end
endmodule
