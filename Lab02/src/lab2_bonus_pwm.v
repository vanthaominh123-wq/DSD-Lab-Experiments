// ============================================================================
//  DSD Lab 2 - Additional exercise : PWM LED dimmer
//  An 8-bit counter runs on every clock; the LEDs are on while cnt < duty.
//  PWM frequency = 50 MHz / 256 = 195 kHz (far too fast to see flicker).
//   SW[7:0]  = duty cycle (0 = off ... 255 = almost full brightness)
//   LEDR, LEDG = PWM output        HEX1 HEX0 = duty (hex)
//   HEX5..HEX3 = duty in percent (0..99, rounded down)   KEY[3] = reset
// ============================================================================
module pwm8 (input clk, input rst_n, input [7:0] duty, output pwm);
  reg [7:0] cnt;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) cnt <= 8'd0;
    else        cnt <= cnt + 8'd1;
  assign pwm = (cnt < duty);
endmodule

module lab2_bonus_pwm (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
                       output [17:0] LEDR, output [8:0] LEDG,
                       output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire pwm;
  pwm8 u_pwm (.clk(CLOCK_50), .rst_n(KEY[3]), .duty(SW[7:0]), .pwm(pwm));

  // duty in percent = duty * 100 / 256 (0..99), then two BCD digits
  wire [14:0] prod = SW[7:0] * 7'd100;
  wire [6:0]  pct  = prod[14:8];
  wire [3:0]  p_tens = pct / 10;
  wire [3:0]  p_ones = pct % 10;

  assign LEDR = {18{pwm}};
  assign LEDG = {9{pwm}};
  hex7seg h0 (.hex(SW[3:0]), .seg(HEX0));
  hex7seg h1 (.hex(SW[7:4]), .seg(HEX1));
  hex7seg h4 (.hex(p_ones),  .seg(HEX4));
  hex7seg h5 (.hex(p_tens),  .seg(HEX5));
  assign HEX2 = 7'h7F, HEX3 = 7'h7F, HEX6 = 7'h7F, HEX7 = 7'h7F;
endmodule
