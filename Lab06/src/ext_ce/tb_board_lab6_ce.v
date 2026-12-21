// tb_board_lab6_ce: tb_board_lab6 on cpu_board_ce (Lab 11 advanced: clock enable); same checks
//   (Table "Test 1 - step mode" and "Test 2 - run mode") on cpu_board, with small
//   DIV / DB so that the simulation is short.
//   default : prog/fpga  (step table 16 presses + run table)
//   -DMEMTEST: prog/memtest loaded in the FPGA memory (Lab 11 exercise 2)
//   -DORI    : ext_ori processor + ori_test (Lab 12 board demo)
module tb_board_lab6_ce;
  reg        clk = 0, btn_reset = 1, btn_step = 0, run = 0;
  reg  [2:0] sel = 0;
  reg  [4:0] addr = 0;
  wire [31:0] value;
  wire [3:0]  state;
  wire        mw, done, cclk;
  integer     errors = 0, i;
  reg  [31:0] pc_v, ir_v, cyc_at_done;
`ifdef MEMTEST
  localparam MF = "../prog/memtest/memfile.dat";
`elsif ORI
  localparam MF = "../ext_ori/prog_ori/memfile.dat";
`else
  localparam MF = "../prog/fpga/memfile.dat";
`endif
  cpu_board_ce #(.DIV(2), .DB(2), .MEMFILE(MF))
            dut (clk, btn_reset, btn_step, run, sel, addr, value, state, mw, done, cclk);
  always #5 clk = ~clk;
  task press; begin btn_step = 1; #100; btn_step = 0; #100; end endtask
  task show(input [2:0] s, input [4:0] a, input [31:0] exp, input [8*12-1:0] what);
    begin
      sel = s; addr = a; #1;
      if (value !== exp) begin $display("ERROR %-12s = %h, expected %h", what, value, exp); errors = errors + 1; end
      else $display("ok  %-12s = %h", what, value);
    end
  endtask
  // one row of the step table: state, PC, IR after the press
  task row(input integer p, input [3:0] es, input [31:0] epc, input [31:0] eir);
    begin
      sel = 0; #1 pc_v = value; sel = 1; #1 ir_v = value;
      if (state !== es || pc_v !== epc || ir_v !== eir) begin
        $display("ERROR press %2d: S%0d PC=%h IR=%h, expected S%0d %h %h", p, state, pc_v, ir_v, es, epc, eir);
        errors = errors + 1;
      end else $display("ok  press %2d: LEDR[3:0] = S%-2d  PC = %h  IR = %h", p, state, pc_v[15:0], ir_v);
    end
  endtask
  always @(posedge done) begin sel = 5; #1 cyc_at_done = value; end
  initial begin
    #200 btn_reset = 0; #200;
`ifndef MEMTEST `ifndef ORI
    $display("Test 1 - step mode (run = 0):");
    row(0, 0, 32'h0, 32'h0);
    press; row(1, 1, 32'h4, 32'h20020005);   press; row(2, 9, 32'h4, 32'h20020005);
    press; row(3, 10, 32'h4, 32'h20020005);  press; row(4, 0, 32'h4, 32'h20020005);
    show(3, 2, 32'h5, "R[2]");
    press; row(5, 1, 32'h8, 32'h2003000c);   press; row(6, 9, 32'h8, 32'h2003000c);
    press; row(7, 10, 32'h8, 32'h2003000c);  press; row(8, 0, 32'h8, 32'h2003000c);
    show(3, 3, 32'hc, "R[3]");
    press; row(9, 1, 32'hc, 32'h2067fff7);   press; row(10, 9, 32'hc, 32'h2067fff7);
    press; row(11, 10, 32'hc, 32'h2067fff7); press; row(12, 0, 32'hc, 32'h2067fff7);
    show(3, 7, 32'h3, "R[7]");
    press; row(13, 1, 32'h10, 32'h00e22025); press; row(14, 6, 32'h10, 32'h00e22025);
    press; row(15, 7, 32'h10, 32'h00e22025); press; row(16, 0, 32'h10, 32'h00e22025);
    show(3, 4, 32'h7, "R[4]");
    show(5, 0, 32'd16, "cycles");
    // back to the start for the run test, as on the board (press reset)
    btn_reset = 1; #200 btn_reset = 0; #200;
`endif `endif
    $display("Test 2 - run mode (run = 1):");
    run = 1;
    wait (done); #2000;                       // let it run on in the halt loop
    $display("done LED on at cycle counter = %0d", cyc_at_done);
`ifdef MEMTEST
    show(4, 20, 32'h0000000c, "Mem[80]");
    show(4, 21, 32'h00000007, "Mem[84]");
    show(4, 22, 32'h00000005, "Mem[88]");
    show(3, 4, 32'h0000000c, "R[4]");
    show(3, 5, 32'h00000005, "R[5]");
    show(3, 6, 32'h00000007, "R[6]");
    if (cyc_at_done !== 34) begin $display("ERROR done at %0d, expected 34", cyc_at_done); errors = errors + 1; end
`elsif ORI
    show(3, 2, 32'hffffffff, "R[2]");
    show(3, 3, 32'h0000ffff, "R[3]");
    show(3, 4, 32'hffffffff, "R[4]");
    show(3, 5, 32'h00008000, "R[5]");
    show(3, 6, 32'h0000005a, "R[6]");
    show(3, 9, 32'h0000005f, "R[9]");
    show(3, 0, 32'h00000000, "R[0]");
    show(3, 8, 32'h00000007, "R[8]");
    show(4, 20, 32'h0000ffff, "Mem[80]");
    show(4, 21, 32'h00000007, "Mem[84]");
    show(1, 0, 32'h0800000d, "IR (halt)");
    if (cyc_at_done !== 51) begin $display("ERROR done at %0d, expected 51", cyc_at_done); errors = errors + 1; end
`else
    show(3, 2, 32'h7, "R[2]");
    show(3, 7, 32'h7, "R[7]");
    show(3, 5, 32'hb, "R[5]");
    show(4, 20, 32'h7, "Mem[80]");
    show(4, 21, 32'h7, "Mem[84]");
    sel = 0; #1 if (value !== 32'h48 && value !== 32'h4c) begin $display("ERROR PC end %h", value); errors = errors + 1; end
                else $display("ok  PC at end  = %h (halt loop)", value);
    show(1, 0, 32'h08000012, "IR (j halt)");
    if (cyc_at_done !== 62) begin $display("ERROR done at %0d, expected 62", cyc_at_done); errors = errors + 1; end
`endif
    $display("board tables: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
