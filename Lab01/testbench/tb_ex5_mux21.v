`timescale 1ns/1ps
// Testbench - Experiment 5 : 2:1 multiplexer, 3 models
module tb_ex5_mux21;
  reg i0, i1, sel;
  wire y_df, y_bh, y_gl;
  wire expected = sel ? i1 : i0;
  integer i, errors = 0;

  mux21_data_flow   dut_df (.i0(i0), .i1(i1), .sel(sel), .y(y_df));
  mux21_behavioural dut_bh (.i0(i0), .i1(i1), .sel(sel), .y(y_bh));
  mux21_structural  dut_gl (.i0(i0), .i1(i1), .sel(sel), .y(y_gl));

  initial begin
    $dumpfile("tb_ex5_mux21.vcd");
    $dumpvars(0, tb_ex5_mux21);
    $display("H,sel,i1,i0,y");
    for (i = 0; i < 8; i = i + 1) begin
      {sel, i1, i0} = i[2:0];
      #10;
      if (y_df !== expected || y_bh !== expected || y_gl !== expected) begin
        errors = errors + 1;
        $display("ERROR sel=%b i1=%b i0=%b DF=%b BH=%b GL=%b", sel, i1, i0, y_df, y_bh, y_gl);
      end
      $display("V,%0t,%b,%b,%b,%b", $time, sel, i1, i0, y_df);
    end
    #10;
    $display("RESULT ex5 %s  vectors=8  errors=%0d", errors ? "FAIL" : "PASS", errors);
    $finish;
  end
endmodule
