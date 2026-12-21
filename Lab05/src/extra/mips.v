`timescale 1ns/1ps
// mips (bonus): controller + datapath with zeroext, lui, link, jr
//   dbg_ctrl as in rtl/mips.v (the board LEDs are unchanged)
module mips (input         clk, reset, en,
             output [31:0] pc,
             input  [31:0] instr,
             output        memwrite,
             output [31:0] aluout, writedata,
             input  [31:0] readdata,
             input  [4:0]  dbg_ra,
             output [31:0] dbg_rd,
             output [8:0]  dbg_ctrl,
             output [2:0]  dbg_alucontrol);
  wire       memtoreg, alusrc, regdst, regwrite, jump, pcsrc, zero, branch, zeroext, lui, link, jr;
  wire [2:0] alucontrol;
  controller c  (.op(instr[31:26]), .funct(instr[5:0]), .zero(zero),
                 .memtoreg(memtoreg), .memwrite(memwrite), .pcsrc(pcsrc), .alusrc(alusrc),
                 .regdst(regdst), .regwrite(regwrite), .jump(jump), .zeroext(zeroext),
                 .lui(lui), .link(link), .jr(jr), .alucontrol(alucontrol), .branch(branch));
  datapath   dp (.clk(clk), .reset(reset), .en(en), .memtoreg(memtoreg), .pcsrc(pcsrc),
                 .alusrc(alusrc), .regdst(regdst), .regwrite(regwrite), .jump(jump),
                 .zeroext(zeroext), .lui(lui), .link(link), .jr(jr),
                 .alucontrol(alucontrol), .zero(zero), .pc(pc), .instr(instr),
                 .aluout(aluout), .writedata(writedata), .readdata(readdata),
                 .dbg_ra(dbg_ra), .dbg_rd(dbg_rd));
  assign dbg_ctrl = {pcsrc, zero, jump, branch, memtoreg, memwrite, alusrc, regdst, regwrite};
  assign dbg_alucontrol = alucontrol;
endmodule
