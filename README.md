# DSD-Lab-Experiments

Digital System Design Laboratory Experiments

| | |
|---|---|
| **Student name** | Văn Thảo Minh |
| **Student ID** | EEEEIU22097 |
| **Course** | Digital System Design Laboratory |
| **Instructor** | Vo Minh Thanh, M.Eng (School of Electrical Engineering) |
| **Semester** | `<SEMESTER - to be filled in>` |
| **GitHub username** | [vanthaominh123-wq](https://github.com/vanthaominh123-wq) |
| **FPGA board** | Terasic DE2-115 (Intel Cyclone IV E, EP4CE115F29C7) |
| **Tools** | Intel Quartus Prime Lite 20.1, Icarus Verilog, ModelSim, GTKWave |

## Course objectives

- Describe combinational and sequential digital circuits in Verilog (and VHDL) using dataflow, behavioral and structural styles.
- Verify every design with self-checking testbenches and waveforms before it goes to hardware.
- Implement and test the designs on the DE2-115 FPGA kit: pin assignment, timing constraints, compilation, programming and board testing.
- Design finite state machines, controller-datapath systems and memories.
- Build a 32-bit processor step by step: the single-cycle MIPS, the multicycle MIPS, the five-stage pipelined MIPS and the pipelined RISC-V processor, including hazard handling and instruction-set extensions.
- Document the work with laboratory reports and keep it under version control with Git.

## Laboratory experiments

| Experiment | Title | Status |
|---|---|---|
| [Lab01](Lab01/) | Implementation of Basic Combinational Logic Circuits in FPGA using Verilog | Completed |
| [Lab02](Lab02/) | Arithmetic, Display and Sequential Building Blocks in FPGA using Verilog and VHDL | Completed |
| [Lab03](Lab03/) | Finite State Machines, Controller-Datapath Design and Memories (ROM, RAM) in FPGA | Completed |
| [Lab04](Lab04/) | Basic Building Blocks of the Single-Cycle Microprocessor | Completed |
| [Lab05](Lab05/) | Single-Cycle MIPS Microprocessor Design | Completed |
| [Lab06](Lab06/) | Design of a Multicycle MIPS Microprocessor | Completed |
| [Lab07](Lab07/) | Design of a Pipelined MIPS Processor | Completed |
| [Lab08](Lab08/) | Design of a Pipelined RISC-V Processor | Completed |

Every experiment was simulated (all testbenches PASS), compiled in Quartus for the DE2-115 and tested on the board; the board photos are in each `LabXX/evidence/` folder and the final report is in `LabXX/report/`.

## Repository directory structure

```
DSD-Lab-Experiments/
├── README.md            this file
├── .gitignore
├── Lab01/ ... Lab08/
│   ├── README.md        experiment description and results
│   ├── src/             Verilog/VHDL design sources, board top levels, memory files,
│   │   └── quartus/     Quartus project files (.qpf, .qsf with the pin assignments, .sdc)
│   ├── testbench/       testbenches and the scripts that run them
│   ├── simulation/      simulation logs, outputs and small waveform (VCD) files
│   ├── evidence/        board photos, waveform / Quartus screenshots, block diagrams,
│   │   └── quartus/     Quartus summaries (fit, map, sta, flow) and pin reports
│   └── report/          final laboratory report (PDF)
```

## Summary of results

| Lab | Main design | Verification | FPGA result |
|---|---|---|---|
| Lab01 | logic gates, half/full adder, 4-bit ripple-carry adder, 2:1 / 4:1 / 16:1 multiplexers | Icarus Verilog testbenches, RESULT PASS for all 7 experiments | one .sof with all seven experiments, tested on the kit |
| Lab02 | 7-segment decoder, 4-bit ALU with flags, latches/flip-flops, BCD stopwatch, LFSR, VHDL counter, PWM | tb_lab2.v and tb_bcd_vhd.vhd PASS (0 errors) | 7 Quartus revisions, Fmax 168-463 MHz |
| Lab03 | synchronizer, Moore/Mealy "1011" detector, traffic light controller, ROM scroller, RAM recorder | ModelSim / Icarus testbenches PASS | 6 Quartus revisions tested on the kit |
| Lab04 | PC register, adder, fetch path, imem, mux/signext, register file, ALU, dmem, R-type datapath | run_all.sh: every testbench PASS, 97-row board-table testbench PASS | 10 revisions, board test tables completed with photos |
| Lab05 | single-cycle MIPS + bne/ori extension + bonus (andi, slti, lui, jal, jr) | unit tests, golden-model testbench (memfile, fib) PASS | lab5_main 5,598 LEs, Fmax 51.88 MHz; PASS LED and Fibonacci on the board |
| Lab06 | multicycle MIPS (controller FSM) + ori extension | 19 testbenches PASS, mutation tests | processor stepped and run on the DE2-115 |
| Lab07 | 5-stage pipelined MIPS with forwarding, load-use stall, branch in Decode | all testbenches PASS, fault injection F1-F10 detected | ex13_cpu 4,565 LEs on the DE2-115 |
| Lab08 | 5-stage pipelined RISC-V + bne/jalr extension | run_all.sh 26 PASS / 0 FAIL, 200 random programs PASS | ex17_cpu 5,476 LEs on the DE2-115 |
