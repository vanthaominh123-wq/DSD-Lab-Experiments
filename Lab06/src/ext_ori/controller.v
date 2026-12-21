// controller (ext_ori): only the width of alusrcb changes (2 -> 3 bits)
module controller (input        clk, reset,
                   input  [5:0] op, funct,
                   input        zero,
                   output       pcen, memwrite, irwrite, regwrite,
                   output       alusrca, iord, memtoreg, regdst,
                   output [2:0] alusrcb,
                   output [1:0] pcsrc,
                   output [2:0] alucontrol);
  wire [1:0] aluop;
  wire       branch, pcwrite;
  /* verilator lint_off UNUSEDSIGNAL */
  wire [3:0] state;
  /* verilator lint_on UNUSEDSIGNAL */
  maindec md (clk, reset, op, pcwrite, memwrite, irwrite, regwrite,
              alusrca, branch, iord, memtoreg, regdst,
              alusrcb, pcsrc, aluop, state);
  aludec  ad (funct, aluop, alucontrol);
  assign pcen = pcwrite | (branch & zero);
endmodule
