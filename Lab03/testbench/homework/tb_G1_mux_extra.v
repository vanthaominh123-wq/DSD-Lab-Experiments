// Extra test for G1 (own addition): in = 0010 is NOT symmetric, so it exposes swapped select lines
`timescale 1ns/1ps
module tb_G1_mux_extra;
  reg [3:0] in; reg [1:0] s; wire y; integer i, errors;
  mux41beh_v1 m (.in(in), .s(s), .y(y));
  initial begin
    errors = 0;
    $display("G1 extra mux test - student: Van Thao Minh, ID: EEEEIU22097");
    for (in = 4'b0001; in != 4'b0000; in = in << 1)
      for (i = 0; i < 4; i = i + 1) begin
        s = i; #10;
        if (y !== in[s]) errors = errors + 1;
        $display("  in=%b s=%b | y=%b  expected %b", in, s, y, in[s]);
      end
    $display("  errors = %0d", errors);
    $finish;
  end
endmodule
