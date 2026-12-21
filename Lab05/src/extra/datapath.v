`timescale 1ns/1ps
// datapath (bonus): Experiment 6 datapath + lui, jal, jr
//   new:  immext gets lui;  wamux: link -> write register 31;  linkmux: link -> Result = PC + 4
//         jrmux: jr -> PC = R[rs]
module datapath (input         clk, reset, en,
                 input         memtoreg, pcsrc,
                 input         alusrc, regdst,
                 input         regwrite, jump, zeroext, lui, link, jr,
                 input  [2:0]  alucontrol,
                 output        zero,
                 output [31:0] pc,
                 input  [31:0] instr,
                 output [31:0] aluout, writedata,
                 input  [31:0] readdata,
                 input  [4:0]  dbg_ra,
                 output [31:0] dbg_rd);
  wire [4:0]  writereg, writereg0;
  wire [31:0] pcnext, pcnextj, pcnextbr, pcplus4, pcbranch;
  wire [31:0] signimm, signimmsh;
  wire [31:0] srca, srcb;
  wire [31:0] result, result0;

  // ---- fetch
  flopenr #(32) pcreg  (.clk(clk), .reset(reset), .en(en), .d(pcnext), .q(pc));
  adder         pcadd1 (.a(pc), .b(32'd4), .y(pcplus4));

  // ---- register file, immediate unit, ALU
  regfile     rf      (.clk(clk), .we3(regwrite & en),
                       .ra1(instr[25:21]), .ra2(instr[20:16]), .wa3(writereg),
                       .wd3(result), .rd1(srca), .rd2(writedata),
                       .ra3(dbg_ra), .rd3(dbg_rd));
  mux2 #(5)   wrmux   (.d0(instr[20:16]), .d1(instr[15:11]), .s(regdst), .y(writereg0));
  mux2 #(5)   wamux   (.d0(writereg0), .d1(5'd31), .s(link), .y(writereg));          // jal -> $ra
  immext      se      (.a(instr[15:0]), .zeroext(zeroext), .lui(lui), .y(signimm));
  mux2 #(32)  srcbmux (.d0(writedata), .d1(signimm), .s(alusrc), .y(srcb));
  alu         alu     (.a(srca), .b(srcb), .alucontrol(alucontrol), .result(aluout), .zero(zero));

  // ---- result
  mux2 #(32)  resmux  (.d0(aluout), .d1(readdata), .s(memtoreg), .y(result0));
  mux2 #(32)  linkmux (.d0(result0), .d1(pcplus4), .s(link), .y(result));          // jal -> PC + 4

  // ---- next PC: branch, jump, jr
  sl2         immsh   (.a(signimm), .y(signimmsh));
  adder       pcadd2  (.a(pcplus4), .b(signimmsh), .y(pcbranch));
  mux2 #(32)  pcbrmux (.d0(pcplus4), .d1(pcbranch), .s(pcsrc), .y(pcnextbr));
  mux2 #(32)  pcmux   (.d0(pcnextbr), .d1({pcplus4[31:28], instr[25:0], 2'b00}),
                       .s(jump), .y(pcnextj));
  mux2 #(32)  jrmux   (.d0(pcnextj), .d1(srca), .s(jr), .y(pcnext));                 // jr -> R[rs]
endmodule
