// ============================================================================
// Helper modules for the DE2-115 demo top level
// ============================================================================

// 7-segment decoder for DE2-115 (segments are ACTIVE LOW, bit order g f e d c b a)
// code 0..15 = hex digits 0..F, 16.. = letters used to show the model name
module seg7 (input [4:0] code, output reg [6:0] seg);
  always @(*) begin
    case (code)
      5'd0:  seg = 7'b1000000; // 0
      5'd1:  seg = 7'b1111001; // 1
      5'd2:  seg = 7'b0100100; // 2
      5'd3:  seg = 7'b0110000; // 3
      5'd4:  seg = 7'b0011001; // 4
      5'd5:  seg = 7'b0010010; // 5
      5'd6:  seg = 7'b0000010; // 6
      5'd7:  seg = 7'b1111000; // 7
      5'd8:  seg = 7'b0000000; // 8
      5'd9:  seg = 7'b0010000; // 9
      5'd10: seg = 7'b0001000; // A
      5'd11: seg = 7'b0000011; // b
      5'd12: seg = 7'b1000110; // C
      5'd13: seg = 7'b0100001; // d
      5'd14: seg = 7'b0000110; // E
      5'd15: seg = 7'b0001110; // F
      5'd16: seg = 7'b0001001; // H
      5'd17: seg = 7'b1000010; // G
      5'd18: seg = 7'b1000111; // L
      5'd19: seg = 7'b1001111; // I
      default: seg = 7'b1111111; // blank
    endcase
  end
endmodule

// Push-button conditioner: synchroniser + 20 ms debounce + one-cycle pulse
// when the (active-low) KEY is pressed.
module key_press #(parameter CNT_MAX = 20'd1_000_000) (
  input  clk,
  input  key_n,        // DE2-115 KEY, 0 = pressed
  output reg pressed   // 1 clock-cycle pulse
);
  reg [1:0]  sync = 2'b11;
  reg        stable = 1'b1;
  reg [19:0] cnt = 20'd0;

  always @(posedge clk) begin
    sync    <= {sync[0], key_n};
    pressed <= 1'b0;
    if (sync[1] == stable) begin
      cnt <= 20'd0;
    end else if (cnt == CNT_MAX) begin
      cnt     <= 20'd0;
      stable  <= sync[1];
      pressed <= (sync[1] == 1'b0);   // falling edge = press
    end else begin
      cnt <= cnt + 20'd1;
    end
  end
endmodule
