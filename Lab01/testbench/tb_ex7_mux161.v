`timescale 1ns/1ps
// Testbench - Experiment 7 : 16:1 multiplexer from five 4:1 muxes
// Each 4:1 building block style (DF, GL, CASE, IF) is tested.
// Stimulus: every select value with a walking-one, a walking-zero and 64 random data words.
module tb_ex7_mux161;
  reg  [15:0] in;
  reg  [3:0]  s;
  wire y_df, y_gl, y_ca, y_if;
  wire expected = in[s];
  integer i, j, n = 0, errors = 0;

  mux161_structural #(.MODEL(0)) dut_df (.in(in), .s(s), .y(y_df));
  mux161_structural #(.MODEL(2)) dut_gl (.in(in), .s(s), .y(y_gl));
  mux161_structural #(.MODEL(3)) dut_ca (.in(in), .s(s), .y(y_ca));
  mux161_structural #(.MODEL(4)) dut_if (.in(in), .s(s), .y(y_if));

  task check;
    begin
      #10;
      n = n + 1;
      if (y_df !== expected || y_gl !== expected || y_ca !== expected || y_if !== expected) begin
        errors = errors + 1;
        $display("ERROR s=%0d in=%h DF=%b GL=%b CASE=%b IF=%b", s, in, y_df, y_gl, y_ca, y_if);
      end
    end
  endtask

  initial begin
    $dumpfile("tb_ex7_mux161.vcd");
    $dumpvars(0, tb_ex7_mux161);
    $display("H,in,s,y");
    // fixed pattern 0xA5C3, sweep select -> printed for the waveform/table
    in = 16'hA5C3;
    for (i = 0; i < 16; i = i + 1) begin
      s = i; check;
      $display("V,%0t,%h,%0d,%b", $time, in, s, y_gl);
    end
    for (i = 0; i < 16; i = i + 1)
      for (j = 0; j < 16; j = j + 1) begin
        s = i; in = 16'h0001 << j; check;          // walking one
        in = ~(16'h0001 << j);     check;          // walking zero
      end
    for (i = 0; i < 64; i = i + 1)
      for (j = 0; j < 16; j = j + 1) begin
        in = $random; s = j; check;
      end
    #10;
    $display("RESULT ex7 %s  vectors=%0d  errors=%0d", errors ? "FAIL" : "PASS", n, errors);
    $finish;
  end
endmodule
