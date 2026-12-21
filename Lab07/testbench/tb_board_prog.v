// tb_board_prog: own testbench - the DE2-115 top in RUN mode (SW9 = 1) with any program.
//   compile with -Ptb_board_prog.MF=\"<prog.hex>\" (and the bne files for the bne processor)
//   +dir=<mipsgold folder>  regs.tv = expected final registers (X = never written)
//   +cycles=<n>             run until the cycle counter (sel 101) reaches n
//   After the run every register is read through the display (sel 011, SW4-0 = addr) and compared;
//   the non-zero data-memory words (sel 100) and the done LEDs are printed.
`timescale 1ns/1ps
module tb_board_prog;
  parameter MF = "fpga/mipstest.hex";
  reg         clk = 0;
  reg  [1:0]  KEY = 2'b10;
  reg  [17:0] SW = 18'b10_0000_0000;            // SW9 = run
  wire [17:0] LEDR;
  wire [8:0]  LEDG;
  wire [6:0]  H0, H1, H2, H3, H4, H5, H6, H7;
  reg  [31:0] expregs [0:31];
  reg  [1023:0] dir; reg [8*200:1] f;
  integer     i, cyc, errors = 0, checked = 0, donecyc = -1;
  top_de2_115 #(.DIV(1), .DB(2), .MEMFILE(MF)) dut(clk, KEY, SW, LEDR, LEDG, H0, H1, H2, H3, H4, H5, H6, H7);
  always #10 clk = ~clk;
  function [3:0] dig(input [6:0] s);
    case (s)
      7'b1000000: dig = 4'h0; 7'b1111001: dig = 4'h1; 7'b0100100: dig = 4'h2; 7'b0110000: dig = 4'h3;
      7'b0011001: dig = 4'h4; 7'b0010010: dig = 4'h5; 7'b0000010: dig = 4'h6; 7'b1111000: dig = 4'h7;
      7'b0000000: dig = 4'h8; 7'b0010000: dig = 4'h9; 7'b0001000: dig = 4'hA; 7'b0000011: dig = 4'hB;
      7'b1000110: dig = 4'hC; 7'b0100001: dig = 4'hD; 7'b0000110: dig = 4'hE; 7'b0001110: dig = 4'hF;
      default:    dig = 4'hx;
    endcase
  endfunction
  wire [31:0] shown = {dig(H7), dig(H6), dig(H5), dig(H4), dig(H3), dig(H2), dig(H1), dig(H0)};
  always @(posedge LEDR[9]) begin SW[7:5] = 3'b101; #1 donecyc = shown; end
  initial begin
    if (!$value$plusargs("dir=%s", dir)) dir = "sim/mipstest";
    if (!$value$plusargs("cycles=%d", cyc)) cyc = 30;
    $sformat(f, "%0s/regs.tv", dir); $readmemh(f, expregs);
    repeat (12) @(posedge clk); KEY[0] = 1;                       // release reset: the CPU runs
    SW[7:5] = 3'b101;
    while (shown < cyc) @(posedge clk);
    SW[9] = 0; repeat (8) @(posedge clk);                         // stop the slow clock
    $display("program %0s, stopped at cycle counter %0d", MF, shown);
    SW[7:5] = 3'b011;
    for (i = 1; i < 32; i = i + 1) begin
      SW[4:0] = i; #1;
      if (expregs[i] !== 32'hxxxxxxxx) begin
        checked = checked + 1;
        if (shown !== expregs[i]) begin errors = errors + 1; $display("ERROR R[%0d] = %h expected %h", i, shown, expregs[i]); end
        else $display("ok  R[%0d] = %h", i, shown);
      end
    end
    SW[7:5] = 3'b100;
    for (i = 0; i < 32; i = i + 1) begin SW[4:0] = i; #1 if (shown !== 0) $display("    Mem[%0d] = %h", 4 * i, shown); end
    if (donecyc >= 0) $display("done LED (LEDR9) on at cycle counter %0d", donecyc);
    else              $display("done LED stays off (program does not write 7 to address 84)");
    if (errors == 0) $display("board run: %0d registers checked, 0 errors -> PASS", checked);
    else             $display("board run: %0d errors -> FAIL", errors);
    $finish;
  end
endmodule
