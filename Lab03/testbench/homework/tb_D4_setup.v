// D4 experiment (own addition): d changes <lead> ns before the rising edge at 30 ns.  Van Thao Minh, EEEEIU22097
`timescale 1ns/1ps
module tb_D4_setup;
  reg d, clk, clrn, prn; wire q, qn; integer lead;
  dff_gl dut (.d(d), .clk(clk), .clrn(clrn), .prn(prn), .q(q), .qn(qn));
  initial begin
    $display("D4 setup-time experiment - student: Van Thao Minh, ID: EEEEIU22097");
    for (lead = 0; lead <= 4; lead = lead + 1) begin
      clk = 0; d = 0; prn = 1; clrn = 0; #5 clrn = 1; #(25 - lead) d = 1; #(lead) clk = 1; #8;
      $display("  d: 0->1 %0d ns before the edge  ->  q = %b qn = %b  %s", lead, q, qn,
               (q === 1'b1) ? "(captured 1)" : (q === 1'b0) ? "(missed: still 0)" : "(unknown)");
      #10 clk = 0; #10;
    end
    $finish;
  end
endmodule
