// tb_lab_tables: own addition - checks every row of the board test tables of
//   Lab Exercises 0-5 and 9 on lab_demos (the same module the FPGA runs).
//   One lab_demos instance per LAB value; buttons are already debounced here.
//   Lab 9 digits 2-0 = {000, IorD, MemtoReg, RegDst, ALUSrcB, PCSrc, ALUOp} (IorD = 0x100)
module tb_lab_tables;
  reg        clk = 0, rst = 0, stp = 0;
  reg  [9:0] sw [0:9];
  wire [9:0] led [0:9];
  wire [15:0] hex [0:9];
  integer errors = 0, rows = 0;
  always #5 clk = ~clk;
  lab_demos #(0) d0 (clk, rst, stp, sw[0], led[0], hex[0]);
  lab_demos #(1) d1 (clk, rst, stp, sw[1], led[1], hex[1]);
  lab_demos #(2) d2 (clk, rst, stp, sw[2], led[2], hex[2]);
  lab_demos #(3) d3 (clk, rst, stp, sw[3], led[3], hex[3]);
  lab_demos #(4) d4 (clk, rst, stp, sw[4], led[4], hex[4]);
  lab_demos #(5) d5 (clk, rst, stp, sw[5], led[5], hex[5]);
  lab_demos #(9) d9 (clk, rst, stp, sw[9], led[9], hex[9]);
  task press;  begin stp = 1; #20; stp = 0; #20; end endtask
  task preset; begin rst = 1; #20; rst = 0; #20; end endtask
  // check digits (and optionally a LED mask)
  task chk(input integer lab, input [15:0] eh, input [9:0] el, input [9:0] lmask, input [8*28-1:0] what);
    begin
      #1 rows = rows + 1;
      if (hex[lab] !== eh || (led[lab] & lmask) !== (el & lmask)) begin
        $display("ERROR lab%0d %-28s digits %h leds %b, expected %h %b", lab, what, hex[lab], led[lab], eh, el & lmask);
        errors = errors + 1;
      end else $display("ok  lab%0d %-28s digits %h  leds %b", lab, what, hex[lab], led[lab]);
    end
  endtask
  initial begin
    // ---- Lab 0: switches -> LEDs and digits
    sw[0] = 10'b00_0000_0000; chk(0, 16'h0000, 10'b0000000000, 10'h3FF, "sw=00 0000 0000");
    sw[0] = 10'b10_1010_0101; chk(0, 16'h02A5, 10'b1010100101, 10'h3FF, "sw=10 1010 0101");
    sw[0] = 10'b11_1111_1111; chk(0, 16'h03FF, 10'b1111111111, 10'h3FF, "sw=11 1111 1111");
    // ---- Lab 1: mux4 #(2)
    sw[1] = {2'b00, 8'b11100100}; chk(1, 16'h0000, 10'd0, 10'h003, "s=00 d=11 10 01 00");
    sw[1] = {2'b01, 8'b11100100}; chk(1, 16'h0001, 10'd1, 10'h003, "s=01 d=11 10 01 00");
    sw[1] = {2'b10, 8'b11100100}; chk(1, 16'h0002, 10'd2, 10'h003, "s=10 d=11 10 01 00");
    sw[1] = {2'b11, 8'b11100100}; chk(1, 16'h0003, 10'd3, 10'h003, "s=11 d=11 10 01 00");
    sw[1] = {2'b10, 8'b00011011}; chk(1, 16'h0001, 10'd1, 10'h003, "s=10 d=00 01 10 11");
    // ---- Lab 2: flopenr #(8) clocked by STEP
    preset;                                 chk(2, 16'h0000, 10'd0, 10'h0FF, "press reset");
    sw[2] = {2'b01, 8'h56}; press;          chk(2, 16'h0056, 10'h56, 10'h0FF, "en=1 sw=56, step");
    sw[2] = {2'b00, 8'hFF}; press;          chk(2, 16'h0056, 10'h56, 10'h0FF, "en=0 sw=FF, step (hold)");
    sw[2] = {2'b01, 8'hFF}; press;          chk(2, 16'h00FF, 10'hFF, 10'h0FF, "en=1 sw=FF, step");
    preset;                                 chk(2, 16'h0000, 10'd0, 10'h0FF, "press reset");
    // ---- Lab 3: 4-bit ALU calculator, LED9 = Zero
    sw[3] = {2'b00, 4'b0011, 4'b0101}; chk(3, 16'h0008, 10'h000, 10'h200, "5 + 3");
    sw[3] = {2'b01, 4'b0101, 4'b0011}; chk(3, 16'hFFFE, 10'h000, 10'h200, "3 - 5");
    sw[3] = {2'b01, 4'b0101, 4'b0101}; chk(3, 16'h0000, 10'h200, 10'h200, "5 - 5 (Zero)");
    sw[3] = {2'b11, 4'b0001, 4'b1110}; chk(3, 16'h0001, 10'h000, 10'h200, "slt(-2, 1)");
    sw[3] = {2'b10, 4'b1100, 4'b0011}; chk(3, 16'hFFFF, 10'h000, 10'h200, "3 | -4");
    // ---- Lab 4: register file, STEP writes R[sw4-0] <- sw9-5
    sw[4] = {5'd21, 5'd3}; press;      chk(4, 16'h0015, 10'd0, 10'd0, "$3 <- 21, step");
    sw[4] = {5'd7, 5'd4};  press;      chk(4, 16'h0007, 10'd0, 10'd0, "$4 <- 7, step");
    sw[4] = {5'd30, 5'd3};             chk(4, 16'h0015, 10'd0, 10'd0, "show $3, no press");
    sw[4] = {5'd9, 5'd0};  press;      chk(4, 16'h0000, 10'd0, 10'd0, "$0 <- 9, step");
    // ---- Lab 5: memory browser (memfile.dat = prog/main)
    sw[5] = {1'b0, 3'b0, 6'd0};  chk(5, 16'h0005, 10'd0, 10'd0, "word 0 low");
    sw[5] = {1'b1, 3'b0, 6'd0};  chk(5, 16'h2002, 10'd0, 10'd0, "word 0 high");
    sw[5] = {1'b0, 3'b0, 6'd2};  chk(5, 16'hFFF7, 10'd0, 10'd0, "word 2 low");
    sw[5] = {1'b1, 3'b0, 6'd6};  chk(5, 16'h10A7, 10'd0, 10'd0, "word 6 high");
    sw[5] = {1'b0, 3'b0, 6'd17}; chk(5, 16'h0054, 10'd0, 10'd0, "word 17 low");
    // ---- Lab 9: maindec on STEP, digit 3 = state, LED[9:4] = PCWr MemWr IRWr RegWr SrcA Br
    sw[9] = 10'b0000_100011; preset; chk(9, {4'h0, 12'h010}, 10'b101000_0000, 10'h3FF, "lw  reset  S0");
    press; chk(9, {4'h1, 12'h030}, 10'b000000_0001, 10'h3FF, "lw  press 1  S1");
    press; chk(9, {4'h2, 12'h020}, 10'b000010_0010, 10'h3FF, "lw  press 2  S2");
    press; chk(9, {4'h3, 12'h100}, 10'b000000_0011, 10'h3FF, "lw  press 3  S3 (IorD)");
    press; chk(9, {4'h4, 12'h080}, 10'b000100_0100, 10'h3FF, "lw  press 4  S4");
    press; chk(9, {4'h0, 12'h010}, 10'b101000_0000, 10'h3FF, "lw  press 5  S0");
    sw[9] = 10'b0000_000100; press; press; chk(9, {4'h8, 12'h005}, 10'b000011_1000, 10'h3FF, "beq press 1,2  S8");
    press;
    sw[9] = 10'b0000_000010; press; press; chk(9, {4'hB, 12'h008}, 10'b100000_1011, 10'h3FF, "j   press 1,2  S11");
    $display("lab tables: %0d rows, %0d errors -> %s", rows, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
