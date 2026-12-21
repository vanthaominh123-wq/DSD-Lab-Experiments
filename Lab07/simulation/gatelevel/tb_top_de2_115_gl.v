// tb_top_de2_115: own testbench - the DE2-115 top level (pins as on the board) running mipstest.
//   KEY active low, small DIV/DB. After every STEP press the eight digits are decoded back to a
//   32-bit number and compared with the board simulation table (tb_cpu_board, Table 13.3):
//   PCF (sel 000) and InstrD (sel 001), the hazard LEDs on LEDR and the forwarding LEDs on LEDG.
`timescale 1ns/1ps
module tb_top_de2_115;   // gate-level copy (sim/gatelevel)
  reg         clk = 0;
  reg  [1:0]  KEY = 2'b10;                       // KEY0 pressed (reset), KEY1 released
  reg  [17:0] SW = 0;
  wire [17:0] LEDR;
  wire [8:0]  LEDG;
  wire [6:0]  H0, H1, H2, H3, H4, H5, H6, H7;
  integer     n, errors = 0;
  reg  [31:0] pc, ins;
  reg  [31:0] exp_pc [0:25];
  reg  [31:0] exp_in [0:25];
  reg  [7:0]  exp_hz [0:25];                     // {FwdD, FBE[1:0], FAE[1:0], FlushD, FlushE, StallD}
  // gate-level netlist of Quartus (DIV = 4, DB = 2 set in the revision), named port connection
  top_de2_115 dut(.CLOCK_50(clk), .KEY(KEY), .SW(SW), .LEDR(LEDR), .LEDG(LEDG), .HEX0(H0), .HEX1(H1), .HEX2(H2),
                  .HEX3(H3), .HEX4(H4), .HEX5(H5), .HEX6(H6), .HEX7(H7));
  always #10 clk = ~clk;
  function [3:0] dig(input [6:0] s);             // active-low seven segments -> hex digit
    case (s)
      7'b1000000: dig = 4'h0; 7'b1111001: dig = 4'h1; 7'b0100100: dig = 4'h2; 7'b0110000: dig = 4'h3;
      7'b0011001: dig = 4'h4; 7'b0010010: dig = 4'h5; 7'b0000010: dig = 4'h6; 7'b1111000: dig = 4'h7;
      7'b0000000: dig = 4'h8; 7'b0010000: dig = 4'h9; 7'b0001000: dig = 4'hA; 7'b0000011: dig = 4'hB;
      7'b1000110: dig = 4'hC; 7'b0100001: dig = 4'hD; 7'b0000110: dig = 4'hE; 7'b0001110: dig = 4'hF;
      default:    dig = 4'hx;
    endcase
  endfunction
  function [31:0] shown(input dummy);
    shown = {dig(H7), dig(H6), dig(H5), dig(H4), dig(H3), dig(H2), dig(H1), dig(H0)};
  endfunction
  task press; begin KEY[1] = 0; repeat (12) @(posedge clk); KEY[1] = 1; repeat (12) @(posedge clk); end endtask
  task check(input [31:0] got, input [31:0] exp, input [8*12:1] what);
    if (got !== exp) begin errors = errors + 1; $display("ERROR %0s: shown %h expected %h", what, got, exp); end
  endtask
  initial begin
    // expected rows = the board simulation of the code pack (logs/lab13.log, Table 13.3)
    exp_pc[ 0]=32'h00; exp_in[ 0]=32'h00000000; exp_hz[ 0]=8'b0_00_00_000;
    exp_pc[ 1]=32'h04; exp_in[ 1]=32'h20020005; exp_hz[ 1]=8'b0_00_00_000;
    exp_pc[ 2]=32'h08; exp_in[ 2]=32'h2003000c; exp_hz[ 2]=8'b0_00_00_000;
    exp_pc[ 3]=32'h0c; exp_in[ 3]=32'h2067fff7; exp_hz[ 3]=8'b0_00_00_000;
    exp_pc[ 4]=32'h10; exp_in[ 4]=32'h00e22025; exp_hz[ 4]=8'b0_00_10_000;
    exp_pc[ 5]=32'h14; exp_in[ 5]=32'h00642824; exp_hz[ 5]=8'b0_00_10_000;
    exp_pc[ 6]=32'h18; exp_in[ 6]=32'h00a42820; exp_hz[ 6]=8'b1_10_00_000;
    exp_pc[ 7]=32'h1c; exp_in[ 7]=32'h10a7000a; exp_hz[ 7]=8'b1_01_10_011;
    exp_pc[ 8]=32'h1c; exp_in[ 8]=32'h10a7000a; exp_hz[ 8]=8'b1_00_00_000;
    exp_pc[ 9]=32'h20; exp_in[ 9]=32'h0064202a; exp_hz[ 9]=8'b0_00_01_000;
    exp_pc[10]=32'h24; exp_in[10]=32'h10800001; exp_hz[10]=8'b0_00_00_011;
    exp_pc[11]=32'h24; exp_in[11]=32'h10800001; exp_hz[11]=8'b1_00_00_100;
    exp_pc[12]=32'h28; exp_in[12]=32'h00000000; exp_hz[12]=8'b0_00_01_000;
    exp_pc[13]=32'h2c; exp_in[13]=32'h00e2202a; exp_hz[13]=8'b0_00_00_000;
    exp_pc[14]=32'h30; exp_in[14]=32'h00853820; exp_hz[14]=8'b0_00_00_000;
    exp_pc[15]=32'h34; exp_in[15]=32'h00e23822; exp_hz[15]=8'b0_00_10_000;
    exp_pc[16]=32'h38; exp_in[16]=32'hac670044; exp_hz[16]=8'b1_00_10_000;
    exp_pc[17]=32'h3c; exp_in[17]=32'h8c020050; exp_hz[17]=8'b0_10_00_000;
    exp_pc[18]=32'h40; exp_in[18]=32'h08000011; exp_hz[18]=8'b0_00_00_100;
    exp_pc[19]=32'h44; exp_in[19]=32'h00000000; exp_hz[19]=8'b0_00_00_000;
    exp_pc[20]=32'h48; exp_in[20]=32'hac020054; exp_hz[20]=8'b0_00_00_000;
    exp_pc[21]=32'h4c; exp_in[21]=32'h08000012; exp_hz[21]=8'b0_00_00_100;
    exp_pc[22]=32'h48; exp_in[22]=32'h00000000; exp_hz[22]=8'b0_00_00_000;
    exp_pc[23]=32'h4c; exp_in[23]=32'h08000012; exp_hz[23]=8'b0_00_00_100;
    exp_pc[24]=32'h48; exp_in[24]=32'h00000000; exp_hz[24]=8'b0_00_00_000;
    exp_pc[25]=32'h4c; exp_in[25]=32'h08000012; exp_hz[25]=8'b0_00_00_100;
    
    repeat (12) @(posedge clk); KEY[0] = 1; repeat (12) @(posedge clk);
    $display("press | HEX7..0 sel=000  sel=001  | LEDR[3:0] LEDG[3:0] | LEDR9 done");
    for (n = 0; n <= 25; n = n + 1) begin
      SW[7:5] = 3'b000; #1 pc = shown(0);
      SW[7:5] = 3'b001; #1 ins = shown(0);
      $display("%5d | %h %h |   %b      %b     |   %b", n, pc, ins, LEDR[3:0], LEDG[3:0], LEDR[9]);
      check(pc, exp_pc[n], "PCF");  check(ins, exp_in[n], "InstrD");
      check({LEDR[3], LEDG[3:2], LEDG[1:0], LEDR[2:0]}, exp_hz[n], "hazard LEDs");
      check(LEDG[7:5], 3'b001, "LEDG sel");
      press;
    end
    if (LEDR[9] !== 1'b1 || LEDG[8] !== 1'b1) begin errors = errors + 1; $display("ERROR done LED off"); end
    SW[7:5] = 3'b011;
    SW[4:0] = 2; #1 check(shown(0), 32'h7, "R[2]");   SW[4:0] = 5; #1 check(shown(0), 32'hb, "R[5]");
    SW[4:0] = 7; #1 check(shown(0), 32'h7, "R[7]");
    SW[7:5] = 3'b100; SW[4:0] = 20; #1 check(shown(0), 32'h7, "Mem[80]");
    SW[4:0] = 21; #1 check(shown(0), 32'h7, "Mem[84]");
    SW[7:5] = 3'b101; #1 check(shown(0), 32'd26, "cycles");
    $display("R[2] = %h, Mem[84] via HEX = 7, cycles = 26, done LEDs on", 32'h7);
    if (errors == 0) $display("top_de2_115: 0 errors -> PASS"); else $display("top_de2_115: %0d errors -> FAIL", errors);
    $finish;
  end
endmodule
