<p align="center">
  <img src="assets/banner.svg" alt="Văn Thảo Minh - Digital System Design Laboratory, Verilog and FPGA on the DE2-115" width="100%">
</p>

<p align="center">
  <img alt="Verilog" src="https://img.shields.io/badge/Verilog-HDL-1f4a3b?style=for-the-badge">
  <img alt="VHDL" src="https://img.shields.io/badge/VHDL-mixed_language-1f4a3b?style=for-the-badge">
  <img alt="Quartus Prime 20.1" src="https://img.shields.io/badge/Quartus_Prime-20.1-1f4a3b?style=for-the-badge">
  <img alt="Board: DE2-115" src="https://img.shields.io/badge/Board-DE2--115-d8b25a?style=for-the-badge">
  <img alt="Labs completed: 8 of 8" src="https://img.shields.io/badge/Labs-8_of_8_completed-ff4a3d?style=for-the-badge">
</p>

<p align="center">
  <a href="#laboratory-experiments">Experiments</a> &nbsp;|&nbsp;
  <a href="#on-the-board">On the board</a> &nbsp;|&nbsp;
  <a href="#summary-of-results">Results</a> &nbsp;|&nbsp;
  <a href="#repository-directory-structure">Repository structure</a>
</p>

# DSD-Lab-Experiments

Digital System Design Laboratory Experiments

| | |
|---|---|
| **Student name** | Văn Thảo Minh |
| **Student ID** | EEEEIU22097 |
| **Course** | Digital System Design Laboratory |
| **Instructor** | Vo Minh Thanh, M.Eng (School of Electrical Engineering) |
| **Semester** | Semester 1, 2026-2027 |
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

## From gates to a processor

```mermaid
flowchart LR
  A["Lab01<br/>Gates, adders, muxes"] --> B["Lab02<br/>ALU, counters, display"]
  B --> C["Lab03<br/>FSM, ROM, RAM"]
  C --> D["Lab04<br/>CPU building blocks"]
  D --> E["Lab05<br/>Single-cycle MIPS"]
  E --> F["Lab06<br/>Multicycle MIPS"]
  F --> G["Lab07<br/>Pipelined MIPS"]
  G --> H["Lab08<br/>Pipelined RISC-V"]
```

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

## On the board

Photos of the DE2-115 taken during the board tests. Click a photo to open the lab.

<table>
  <tr>
    <td align="center" width="33%"><a href="Lab03/"><img src="assets/lab03.jpg" alt="Lab03 on the DE2-115 board" width="100%"></a><br><b>Lab03</b>: message scrolling from ROM</td>
    <td align="center" width="33%"><a href="Lab04/"><img src="assets/lab04.jpg" alt="Lab04 on the DE2-115 board" width="100%"></a><br><b>Lab04</b>: ALU, <code>slt</code> result = 1</td>
    <td align="center" width="33%"><a href="Lab05/"><img src="assets/lab05.jpg" alt="Lab05 on the DE2-115 board" width="100%"></a><br><b>Lab05</b>: <code>lui</code> + <code>ori</code> build 0x12345678</td>
  </tr>
  <tr>
    <td align="center" width="33%"><a href="Lab06/"><img src="assets/lab06.jpg" alt="Lab06 on the DE2-115 board" width="100%"></a><br><b>Lab06</b>: <code>ori</code> zero-extension: 0x0000FFFF</td>
    <td align="center" width="33%"><a href="Lab07/"><img src="assets/lab07.jpg" alt="Lab07 on the DE2-115 board" width="100%"></a><br><b>Lab07</b>: program finished, final value 7</td>
    <td align="center" width="33%"><a href="Lab08/"><img src="assets/lab08.jpg" alt="Lab08 on the DE2-115 board" width="100%"></a><br><b>Lab08</b>: clock 17: load-use stall, PC = 0x40</td>
  </tr>
</table>

## Repository directory structure

```
DSD-Lab-Experiments/
├── README.md            this file
├── .gitignore
├── assets/              banner and photos used in this README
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
