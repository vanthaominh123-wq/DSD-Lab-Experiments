// ============================================================================
//  DSD Lab 3 - Experiment 4 : ROM - scrolling message on the 8 HEX displays
//  The ROM stores 7-segment patterns (one character per word).  A 56-bit
//  shift register holds the eight displayed characters; on every tick it
//  shifts left by one character and the next ROM word enters at HEX0.
// ============================================================================
`timescale 1ns/1ps
// msg_rom : 32 x 7 ROM with SYNCHRONOUS read (q valid one clock after addr)
//   7-segment codes, active low, gfedcba
//   message (31 characters): "HELLO dSd LAb3 - EEEEIU22097   "
//   = text (17) + student ID EEEEIU22097 (11) + three blanks (3)
module msg_rom (input clk, input [4:0] addr, output reg [6:0] q);
  (* romstyle = "M9K" *) reg [6:0] mem [0:31];
  initial $readmemb("msg.txt", mem);   // 32 lines of 7-bit codes
  always @(posedge clk) q <= mem[addr];
endmodule

// scroller : address counter + 8-character shift register
module scroller #(parameter [4:0] LEN = 5'd31)
  (input clk, input rst_n, input step, output [55:0] disp, output [4:0] addr_o);
  reg  [4:0]  addr;
  reg  [55:0] sh;
  wire [6:0]  ch;
  msg_rom rom (.clk(clk), .addr(addr), .q(ch));
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      addr <= 5'd0;
      sh   <= {56{1'b1}};                            // all blank
    end else if (step) begin
      sh   <= {sh[48:0], ch};                        // shift left one character, new one at HEX0
      addr <= (addr == LEN - 5'd1) ? 5'd0 : addr + 5'd1;
    end
  assign disp   = sh;
  assign addr_o = addr;
endmodule

// Top level
//   SW[1:0] speed (1, 2, 4, 8 characters/s)   SW[2] = pause   KEY[3] = reset
//   HEX7..HEX0 = scrolling text        LEDR[4:0] = ROM address
module lab3_ex4 #(parameter integer CLK_HZ = 50_000_000)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3];
  wire t1, t2, t4, t8, tick;
  wire [55:0] d;
  wire [4:0]  a;
  tick_gen #(.N(CLK_HZ))     g1 (.clk(clk), .rst_n(rst_n), .tick(t1));
  tick_gen #(.N(CLK_HZ / 2)) g2 (.clk(clk), .rst_n(rst_n), .tick(t2));
  tick_gen #(.N(CLK_HZ / 4)) g4 (.clk(clk), .rst_n(rst_n), .tick(t4));
  tick_gen #(.N(CLK_HZ / 8)) g8 (.clk(clk), .rst_n(rst_n), .tick(t8));
  assign tick = (SW[1:0] == 2'd0) ? t1 : (SW[1:0] == 2'd1) ? t2 : (SW[1:0] == 2'd2) ? t4 : t8;
  scroller #(.LEN(5'd31)) u_sc (.clk(clk), .rst_n(rst_n), .step(tick & ~SW[2]),
                               .disp(d), .addr_o(a));
  assign {HEX7, HEX6, HEX5, HEX4, HEX3, HEX2, HEX1, HEX0} = d;
  assign LEDR = {13'b0, a};
  assign LEDG = {8'b0, SW[2]};
endmodule
