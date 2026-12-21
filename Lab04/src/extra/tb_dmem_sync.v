// tb_dmem_sync: synchronous-read data memory - the data appears one clock after the address
//   Van Thao Minh, EEEEIU22097
`timescale 1ns/1ps
module tb_dmem_sync;
  reg clk = 0, we = 0; reg [31:0] a = 0, wd = 0; wire [31:0] rd; integer errors = 0;
  dmem_sync dut (.clk(clk), .we(we), .a(a), .wd(wd), .rd(rd));
  always #5 clk = ~clk;
  initial begin
    @(negedge clk) a = 4; wd = 55; we = 1;
    @(negedge clk) $display("write cycle  : a=4 we=1 -> rd = %0d (old data, read-first)", rd); if (rd !== 0) errors = errors + 1;
    we = 0; a = 8;
    @(negedge clk) $display("address 8    : rd = %0d (still 0, not written)", rd); if (rd !== 0) errors = errors + 1;
    a = 4; #1 $display("address -> 4 : rd = %0d immediately (no clock yet: rd is a register)", rd);
    if (rd !== 0) errors = errors + 1;
    @(negedge clk) $display("one clock later: rd = %0d", rd); if (rd !== 55) errors = errors + 1;
    $display("dmem_sync: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
