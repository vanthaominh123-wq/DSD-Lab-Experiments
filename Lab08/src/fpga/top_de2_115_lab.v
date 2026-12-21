`timescale 1ns/1ps
// top_de2_115_lab: DE2-115 top level of the demos of Lab Exercises 0, 1, 2, 3 and 5 (fpga/lab_demos.v)
//   (own port of the LAB0..LAB5 part of fpga/top_de10lite.v; the design is chosen with the
//    parameter LAB instead of a `define, so that every demo is its own Quartus revision)
//   SW9..SW0 inputs, LEDR9..LEDR0 and HEX3..HEX0 outputs, KEY0 reset, KEY1 step; HEX7..4 dark
module top_de2_115_lab #(parameter LAB = 0)
                        (input         CLOCK_50,
                         input  [3:0]  KEY,
                         input  [17:0] SW,
                         output [17:0] LEDR,
                         output [8:0]  LEDG,
                         output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire [15:0] value;
  wire [9:0]  leds;
  wire        reset, step;
  debounce #(19) dbr (CLOCK_50, ~KEY[0], reset);
  debounce #(19) dbs (CLOCK_50, ~KEY[1], step);
  generate
    if (LAB == 0)      lab0_demo d (SW[9:0], value, leds);
    else if (LAB == 1) lab1_demo d (step, reset, SW[9:0], value, leds);
    else if (LAB == 2) lab2_demo d (SW[9:0], value, leds);
    else if (LAB == 3) lab3_demo d (SW[9:0], value, leds);
    else               lab5_demo d (SW[9:0], value, leds);
  endgenerate
  hex7seg h0 (value[3:0], HEX0);   hex7seg h1 (value[7:4], HEX1);
  hex7seg h2 (value[11:8], HEX2);  hex7seg h3 (value[15:12], HEX3);
  assign {HEX7, HEX6, HEX5, HEX4} = {28{1'b1}};
  assign LEDR = {8'b0, leds};
  assign LEDG = 9'b0;
endmodule
