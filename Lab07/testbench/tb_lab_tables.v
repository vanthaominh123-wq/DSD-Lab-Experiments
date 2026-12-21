// tb_lab_tables: own testbench - the FPGA tables of Lab Exercises 0-4 (manual Tables 1.3, 2.4, 3.4,
//   4.1/4.2) checked on lab_demos, the same module the DE2-115 top top_de2_115_lab programs.
`timescale 1ns/1ps
module tb_lab_tables;
  reg        clk = 0, rst = 0, step = 0;
  reg  [9:0] sw = 0;
  wire [9:0] led0, led1, led2, led3, led4;
  wire [15:0] hex0, hex1, hex2, hex3, hex4;
  integer errors = 0, rows = 0, i;
  lab_demos #(0) l0 (clk, rst, step, sw, led0, hex0);
  lab_demos #(1) l1 (clk, rst, step, sw, led1, hex1);
  lab_demos #(2) l2 (clk, rst, step, sw, led2, hex2);
  lab_demos #(3) l3 (clk, rst, step, sw, led3, hex3);
  lab_demos #(4) l4 (clk, rst, step, sw, led4, hex4);
  task chk(input [8*28:1] what, input [15:0] h, input [15:0] eh, input [9:0] l, input [9:0] el);
    begin
      rows = rows + 1;
      if (h !== eh || l !== el) begin errors = errors + 1;
        $display("ERROR %0s: hex %h led %b, expected hex %h led %b", what, h, l, eh, el); end
      else $display("ok  %-28s hex %h  led %b", what, h, l);
    end
  endtask
  task press; begin #5 step = 1; #5 step = 0; #5; end endtask
  reg [9:0] ctl [0:9];                      // expected {RegWrite..Jump, ALUControl} (Tables 4.1, 4.2)
  reg [1:0] aop [0:9];
  initial begin
    // ---- Lab 0: switches -> LEDs and digits
    sw = 10'h2A5; #1 chk("L0 sw=10 1010 0101", hex0, 16'h02A5, led0, 10'h2A5);
    // ---- Lab 1: Table 1.3 on the 8-bit flopenrc (sw7:0 = d, sw8 = en, sw9 = clear, STEP = clock)
    rst = 1; sw = 10'b00_1010_1010; #2 chk("L1 reset", hex1, 16'h0000, led1, 10'b00_0000_0000);
    rst = 0; sw = 10'b01_1010_1010; press; chk("L1 load AA", hex1, 16'h00AA, led1, 10'b01_1010_1010);
    sw = 10'b00_0101_0101; press;            chk("L1 stall (d=55)", hex1, 16'h00AA, led1, 10'b00_1010_1010);
    sw = 10'b11_0111_0111; press;            chk("L1 flush (d=77)", hex1, 16'h0000, led1, 10'b11_0000_0000);
    sw = 10'b01_0011_1100; press;            chk("L1 load 3C", hex1, 16'h003C, led1, 10'b01_0011_1100);
    sw = 10'b10_1001_1001; press;            chk("L1 stall + clear (d=99)", hex1, 16'h003C, led1, 10'b10_0011_1100);
    sw = 10'b00_1001_1001; rst = 1; #2       chk("L1 async reset", hex1, 16'h0000, led1, 10'b00_0000_0000); rst = 0;
    // ---- Lab 2: Table 2.4 (a = sw3:0, b = sw7:4, s = sw9:8; digits {b, a, y}, LED9 = eqcmp)
    sw = {2'b00, 4'h5, 4'h3}; #1 chk("L2 a=3 b=5 s=00", hex2, 16'h5303, led2, 10'b0_0000_00011);
    sw = {2'b01, 4'h5, 4'h3}; #1 chk("L2 a=3 b=5 s=01", hex2, 16'h5305, led2, 10'b0_0000_00101);
    sw = {2'b10, 4'h5, 4'h3}; #1 chk("L2 a=3 b=5 s=10", hex2, 16'h5308, led2, 10'b0_0000_01000);
    sw = {2'b10, 4'h9, 4'h9}; #1 chk("L2 a=9 b=9 s=10", hex2, 16'h9912, led2, 10'b1_0000_10010);
    sw = {2'b11, 4'hF, 4'hF}; #1 chk("L2 a=F b=F s=11", hex2, 16'hFF1E, led2, 10'b1_0000_11110);
    // ---- Lab 3: Table 3.4 (4-bit signed a = sw3:0, b = sw7:4, sw9:8 = add sub and slt; LED9 = zero)
    sw = {2'b00, 4'd2, 4'd3};    #1 chk("L3 3 + 2", hex3, 16'h0005, led3, 10'b0_00000_0101);
    sw = {2'b01, 4'd3, 4'd3};    #1 chk("L3 3 - 3", hex3, 16'h0000, led3, 10'b1_00000_0000);
    sw = {2'b01, 4'b1101, 4'd2}; #1 chk("L3 2 - (-3)", hex3, 16'h0005, led3, 10'b0_00000_0101);
    sw = {2'b11, 4'd1, 4'b1000}; #1 chk("L3 slt(-8, 1)", hex3, 16'h0001, led3, 10'b0_00000_0001);
    sw = {2'b10, 4'd3, 4'd6};    #1 chk("L3 6 and 3", hex3, 16'h0002, led3, 10'b0_00000_0010);
    // ---- Lab 4: all ten instructions (LEDs 9-3 RegWrite RegDst ALUSrc Branch MemWrite MemtoReg Jump, 2-0 ALUControl)
    ctl[0] = 10'b1100000_010; aop[0] = 2'b10;   // add
    ctl[1] = 10'b1100000_110; aop[1] = 2'b10;   // sub
    ctl[2] = 10'b1100000_000; aop[2] = 2'b10;   // and
    ctl[3] = 10'b1100000_001; aop[3] = 2'b10;   // or
    ctl[4] = 10'b1100000_111; aop[4] = 2'b10;   // slt
    ctl[5] = 10'b1010010_010; aop[5] = 2'b00;   // lw
    ctl[6] = 10'b0010100_010; aop[6] = 2'b00;   // sw
    ctl[7] = 10'b0001000_110; aop[7] = 2'b01;   // beq
    ctl[8] = 10'b1010000_010; aop[8] = 2'b00;   // addi
    ctl[9] = 10'b0000001_010; aop[9] = 2'b00;   // j (ALUOp 00 -> ALUControl 010, not used)
    for (i = 0; i < 10; i = i + 1) begin
      sw = i; #1 chk({"L4 instruction ", 8'h30 + i[7:0]}, hex4, {i[3:0], 2'b00, aop[i], 1'b0, ctl[i][2:0], 4'b0}, led4, ctl[i]);
    end
    if (errors == 0) $display("lab tables: %0d rows, 0 errors -> PASS", rows);
    else             $display("lab tables: %0d rows, %0d errors -> FAIL", rows, errors);
    $finish;
  end
endmodule
