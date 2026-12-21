// cpu_board_ce: Lab 11 advanced exercise - cpu_board WITHOUT a generated clock
//   every register of the CPU, the memory, the cycle counter and the done flag run on the
//   board clock clk (CLOCK_50); a one-clock enable pulse en says "do one CPU step":
//     run = 0 -> en = one pulse per press of STEP (rising edge of the debounced button)
//     run = 1 -> en = one pulse every 2^(DIV+1) board clocks (same rate as div[DIV] in cpu_board)
//   display, sel codes and done are the same as cpu_board
module cpu_board_ce #(parameter DIV = 24, parameter DB = 20, parameter MEMFILE = "memfile.dat")
                    (input         clk,
                     input         btn_reset, btn_step,
                     input         run,
                     input  [2:0]  sel,
                     input  [4:0]  addr,
                     output [31:0] value,
                     output [3:0]  state,
                     output        memwrite_led, done_led, cpu_clk_led);
  wire        reset, step;
  reg  [DIV:0] div = 0;
  reg         step_d = 0;                        // step delayed by one clock (edge detector)
  wire [31:0] adr, writedata, readdata, pc, instr, aluout, regval, memval;
  wire        memwrite;
  reg  [31:0] cycles;
  reg         done;
  debounce #(DB) dbr (clk, btn_reset, reset);
  debounce #(DB) dbs (clk, btn_step,  step);
  always @(posedge clk) begin div <= div + 1'b1; step_d <= step; end
  wire step_pulse = step & ~step_d;              // one clock wide, on the press
  wire tick       = &div;                        // one clock wide, every 2^(DIV+1) clocks
  wire en         = run ? tick : step_pulse;     // the CPU clock ENABLE
  mips_dbg_ce cpu (clk, reset, en, adr, writedata, memwrite, readdata,
                   addr, pc, instr, aluout, regval, state);
  mem_dbg_ce #(MEMFILE) memory (clk, en, memwrite, adr, writedata, readdata, {1'b0, addr}, memval);
  always @(posedge clk or posedge reset)
    if (reset) begin cycles <= 0; done <= 0; end
    else if (en) begin
      cycles <= cycles + 1;
      if (memwrite && adr == 84 && writedata == 7) done <= 1;
    end
  reg [31:0] v;
  always @(*)
    case (sel)
      3'd0: v = pc;       3'd1: v = instr;   3'd2: v = aluout;   3'd3: v = regval;
      3'd4: v = memval;   3'd5: v = cycles;  3'd6: v = adr;      default: v = writedata;
    endcase
  assign value = v;
  assign memwrite_led = memwrite;  assign done_led = done;
  assign cpu_clk_led  = run ? div[DIV] : step;   // LED only: shows the step rate
endmodule
