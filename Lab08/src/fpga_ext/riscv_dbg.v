`timescale 1ns/1ps
// riscv_dbg (EXTENDED with bne and jalr): fpga/riscv_dbg.v with the changes of ext/riscv.v (own file, Lab 8 report)
module riscv_dbg (input         clk, reset,
              output [31:0] PCF,
              input  [31:0] InstrF,
              output        MemWriteM,
              output [31:0] ALUResultM, WriteDataM,
              input  [31:0] ReadDataM,
              // DEBUG
              input  [4:0]  DbgReg,
              output [31:0] DbgRegVal, InstrD, ResultW,
              output [1:0]  ForwardAE, ForwardBE,
              output        StallD, FlushD, FlushE);
  wire [6:0] opD;
  wire [2:0] funct3D;
  wire       funct7b5D;
  wire [1:0] ImmSrcD;
  wire       ZeroE, PCSrcE, JalrE;
  wire [2:0] ALUControlE;
  wire       ALUSrcE, ResultSrcE0;
  wire       RegWriteM, RegWriteW;
  wire [1:0] ResultSrcW;
  wire       StallF;
  wire [4:0] Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW;

  controller c(clk, reset, opD, funct3D, funct7b5D, ImmSrcD,
               FlushE, ZeroE, PCSrcE, JalrE, ALUControlE, ALUSrcE, ResultSrcE0,
               MemWriteM, RegWriteM, RegWriteW, ResultSrcW);

  datapath_dbg dp(clk, reset, StallF, PCF, InstrF,
              opD, funct3D, funct7b5D, StallD, FlushD, ImmSrcD,
              FlushE, ForwardAE, ForwardBE, PCSrcE, JalrE, ALUControlE, ALUSrcE, ZeroE,
              MemWriteM, WriteDataM, ALUResultM, ReadDataM,
              RegWriteW, ResultSrcW,
              Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW,
              DbgReg, DbgRegVal, InstrD, ResultW);

  hazard hu(Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW,
            PCSrcE, ResultSrcE0, RegWriteM, RegWriteW,
            ForwardAE, ForwardBE, StallF, StallD, FlushD, FlushE);
endmodule
