`timescale 1ns/1ps
// dmem_sync: data memory with a SYNCHRONOUS (clocked) read - additional exercise 3
//   the same 64 x 32 memory as dmem, but rd is registered: the data appears one clock after the address.
//   This is the template of a Cyclone IV M9K block, so Quartus can place it in block RAM.
//   Van Thao Minh, EEEEIU22097
module dmem_sync (input         clk, we,
                  input  [31:0] a, wd,
                  output reg [31:0] rd);
  reg [31:0] RAM [0:63];
  integer i;
  initial for (i = 0; i < 64; i = i + 1) RAM[i] = 32'b0;
  always @(posedge clk) begin
    if (we) RAM[a[7:2]] <= wd;
    rd <= RAM[a[7:2]];                    // registered read (old data during a write)
  end
endmodule

// lab4_e9s_top: the board of Experiment 9 with dmem_sync (same switches and displays)
module lab4_e9s_top (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
           output [17:0] LEDR, output [8:0] LEDG,
           output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire        wr;
  wire [31:0] rd;
  key_pulse kp (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[0]), .pulse(wr), .pressed());
  dmem_sync dm (.clk(CLOCK_50), .we(wr & SW[17]), .a({24'b0, SW[13:8], 2'b00}),
                .wd({24'b0, SW[7:0]}), .rd(rd));
  assign LEDR = SW;
  assign LEDG = {8'b0, SW[17]};
  hex7seg h7 (.hex(rd[31:28]), .seg(HEX7));  hex7seg h6 (.hex(rd[27:24]), .seg(HEX6));
  hex7seg h5 (.hex(rd[23:20]), .seg(HEX5));  hex7seg h4 (.hex(rd[19:16]), .seg(HEX4));
  hex7seg h3 (.hex(rd[15:12]), .seg(HEX3));  hex7seg h2 (.hex(rd[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(rd[7:4]),   .seg(HEX1));  hex7seg h0 (.hex(rd[3:0]),   .seg(HEX0));
endmodule
