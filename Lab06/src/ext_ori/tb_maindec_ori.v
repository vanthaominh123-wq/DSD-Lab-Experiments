// tb_maindec_ori: Lab 12 - tb_maindec extended with the ori path S0 S1 S12 S13
//   16-bit control word; the expected word is built signal by signal from the table
module tb_maindec_ori;
  reg        clk = 0, reset = 1;
  reg  [5:0] op;
  wire       pcwrite, memwrite, irwrite, regwrite, alusrca, branch, iord, memtoreg, regdst;
  wire [2:0] alusrcb;
  wire [1:0] pcsrc, aluop;
  wire [3:0] state;
  integer errors = 0, k;
  reg  [15:0] seen;                                    // which states were visited
  maindec dut (clk, reset, op, pcwrite, memwrite, irwrite, regwrite, alusrca, branch,
               iord, memtoreg, regdst, alusrcb, pcsrc, aluop, state);
  always #5 clk = ~clk;
  // bit positions: 15 PCWr 14 MemWr 13 IRWr 12 RegWr 11 SrcA 10 Br 9 IorD 8 M2R 7 RDst
  //                6:4 SrcB  3:2 PCSrc  1:0 ALUOp
  task expect_outputs(input [3:0] s);
    reg [15:0] e, got;
    begin
      e = 0;
      case (s)
        0:  begin e[15] = 1; e[13] = 1; e[6:4] = 3'b001; end
        1:  e[6:4] = 3'b011;
        2:  begin e[11] = 1; e[6:4] = 3'b010; end
        3:  e[9] = 1;
        4:  begin e[12] = 1; e[8] = 1; end
        5:  begin e[14] = 1; e[9] = 1; end
        6:  begin e[11] = 1; e[1:0] = 2'b10; end
        7:  begin e[12] = 1; e[7] = 1; end
        8:  begin e[11] = 1; e[10] = 1; e[3:2] = 2'b01; e[1:0] = 2'b01; end
        9:  begin e[11] = 1; e[6:4] = 3'b010; end
        10: e[12] = 1;
        11: begin e[15] = 1; e[3:2] = 2'b10; end
        12: begin e[11] = 1; e[6:4] = 3'b100; e[1:0] = 2'b11; end   // ORIEX
        13: e[12] = 1;                                              // ORIWB (RegDst = 0: rt)
      endcase
      got = {pcwrite, memwrite, irwrite, regwrite, alusrca, branch, iord,
             memtoreg, regdst, alusrcb, pcsrc, aluop};
      if (got !== e) begin
        $display("ERROR op=%b S%0d: controls %b expected %b", op, s, got, e);
        errors = errors + 1;
      end
      seen[s] = 1'b1;
    end
  endtask
  task run(input [5:0] o, input [23:0] seq, input integer n, input [8*4-1:0] name);
    begin
      op = o;
      for (k = 0; k < n; k = k + 1) begin
        @(negedge clk);
        if (state !== seq[23 - 4*k -: 4]) begin
          $display("ERROR %s: cycle %0d state S%0d expected S%0d", name, k, state, seq[23 - 4*k -: 4]);
          errors = errors + 1;
        end
        expect_outputs(state);
      end
      $display("%-4s: %0d cycles checked", name, n);
    end
  endtask
  initial begin
    seen = 0;
    #16 reset = 0;
    run(6'b100011, 24'h012340, 5, "lw");
    run(6'b101011, 24'h012500, 4, "sw");
    run(6'b000000, 24'h016700, 4, "R");
    run(6'b000100, 24'h018000, 3, "beq");
    run(6'b001000, 24'h019A00, 4, "addi");
    run(6'b000010, 24'h01B000, 3, "j");
    run(6'b001101, 24'h01CD00, 4, "ori");     // NEW: S0 S1 S12 S13
    @(negedge clk); if (state !== 0) begin $display("ERROR: not back in FETCH"); errors = errors + 1; end
    $display("states visited: %b (S13..S0)", seen[13:0]);
    $display("maindec FSM (ori): %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
