// tb_zeroext: zero vs sign extension, and andi $s2, $s1, imm with both (self-checking)
//   Van Thao Minh, EEEEIU22097
`timescale 1ns/1ps
module tb_zeroext;
  reg  [15:0] imm; reg zext;
  wire [31:0] y, res; wire zero;
  reg  [31:0] s1 = 32'd55;                       // $s1 = 55 at the andi of lab4_prog (after lw $s1, 4($zero))
  integer errors = 0;
  extimm u  (.a(imm), .zext(zext), .y(y));
  alu    al (.a(s1), .b(y), .alucontrol(3'b000), .result(res), .zero(zero));   // andi uses the AND of the ALU
  task t(input [15:0] i, input z, input [31:0] ey, input [31:0] er); begin
    imm = i; zext = z; #1;
    $display("imm=%h %s  ext=%h  andi $s2,$s1(=%0d) -> %h (%0d) %s", imm, z ? "zero-ext" : "sign-ext",
             y, s1, res, res, (y === ey && res === er) ? "ok" : "<-- ERROR");
    if (y !== ey || res !== er) errors = errors + 1;
  end endtask
  initial begin
    t(16'h0048, 0, 32'h00000048, 32'h00000000);  // andi $s2,$s1,0x48 (lab4_prog): 0x37 & 0x48 = 0
    t(16'h0048, 1, 32'h00000048, 32'h00000000);
    t(16'h8048, 0, 32'hFFFF8048, 32'h00000000);
    t(16'h8048, 1, 32'h00008048, 32'h00000000);
    s1 = 32'hFFFF0037;                            // a value with ones in the upper half
    t(16'h8048, 0, 32'hFFFF8048, 32'hFFFF0000);   // sign extension keeps the upper 16 bits of $s1
    t(16'h8048, 1, 32'h00008048, 32'h00000000);   // zero extension clears them (MIPS andi)
    $display("zeroext/andi: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
