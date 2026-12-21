// dump_tb_top: second top-level module that only writes a VCD of tb_top
module dump_tb_top;
  initial begin $dumpfile("wave.vcd"); $dumpvars(0, tb_top); end
endmodule
