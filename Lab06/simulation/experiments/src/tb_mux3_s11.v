// tb_mux3_s11: Lab 1 exercise - tb_mux3 with an extra DIRECTED check s = 11 -> d2
module tb_mux3_s11;
  reg  [3:0] d0, d1, d2, expected;
  reg  [1:0] s;
  wire [3:0] y;
  integer i, n11 = 0, errors = 0;
  mux3 #(4) dut (d0, d1, d2, s, y);
  initial begin
    for (i = 0; i < 16384; i = i + 1) begin
      {s, d2, d1, d0} = i; #1;
      expected = (s == 0) ? d0 : (s == 1) ? d1 : d2;
      if (y !== expected) begin
        $display("ERROR s=%b d0=%h d1=%h d2=%h y=%h exp %h", s, d0, d1, d2, y, expected);
        errors = errors + 1;
      end
      if (s == 2'b11) begin                         // NEW: s = 11 must also give d2
        n11 = n11 + 1;
        if (y !== d2) begin
          $display("ERROR s=11: y=%h, expected d2=%h", y, d2); errors = errors + 1;
        end
      end
    end
    $display("mux3: %0d tests (%0d with s = 11 -> d2), %0d errors -> %s",
             i, n11, errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
