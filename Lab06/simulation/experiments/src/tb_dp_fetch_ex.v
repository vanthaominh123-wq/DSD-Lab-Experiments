// tb_dp_fetch_ex: Lab 6 exercises 1 and 2
//   cycle pattern F H S H F H F H : F = fetch (PCEn = IRWrite = 1), H = hold,
//   S = PCEn = 1 but IRWrite = 0 (never produced by the FSM)
//   ALUResult (= PC + 4) is printed in every cycle
module tb_dp_fetch_ex;
  reg         clk = 0, reset = 1, pcen = 0, irwrite = 0;
  wire [31:0] adr, readdata, pc, instr;
  integer     cyc = 0;
  dp_fetch dut (clk, reset, pcen, irwrite, adr, readdata, pc, instr);
  mem #("../prog/main/memfile.dat") memory (clk, 1'b0, adr, 32'b0, readdata);
  always #5 clk = ~clk;
  task step(input p, input ir, input [8*2-1:0] name);
    begin
      pcen = p; irwrite = ir; #3;
      $display("%3d  %s  %b    %b     %h  %h  %h  %h", cyc, name, pcen, irwrite, pc, readdata,
               dut.aluresult, instr);
      @(posedge clk); #1; cyc = cyc + 1;
    end
  endtask
  initial begin
    $dumpfile("dp_fetch_ex.vcd"); $dumpvars(0, tb_dp_fetch_ex);
    @(posedge clk); #1 reset = 0;
    $display("cyc kind pcen irwrite pc        readdata  aluresult instr(IR)");
    step(1, 1, "F "); step(0, 0, "H ");
    step(1, 0, "S "); step(0, 0, "H ");        // PC advances, IR does not load
    step(1, 1, "F "); step(0, 0, "H ");
    step(1, 1, "F "); step(0, 0, "H ");
    $finish;
  end
endmodule
