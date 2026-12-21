#!/bin/bash
# (copy of lab12_faults.sh for the Lab 12 exercises: + program t5_f2f5.asm and fault F10)
# lab12_faults.sh - Lab 12: fault injection. Each fault is a one-line change of the final
#   design; the script runs the seven test programs on the faulty processor and reports
#   which programs detect the fault (FAIL) and which do not (PASS).
cd "$(dirname "$0")/../.." || exit 1
S="src/flopr.v src/flopenr.v src/floprc.v src/mux2.v src/mux3.v src/adder.v src/sl2.v src/signext.v
   src/eqcmp.v src/alu.v src/maindec.v src/aludec.v src/imem.v src/dmem.v src/controller.v src/datapath.v src/mips.v src/top.v"
PROGS="mipstest forward loaduse t1_forward t2_lwstall t3_branch t4_program t5_f2f5"
for p in $PROGS; do [ $p = t5_f2f5 ] && a=sim/experiments/src/$p.asm || a=prog/$p.asm; python3 prog/mipsgold.py $a sim/$p > /dev/null; done
fault() {  # $1 = name, $2 = file, $3 = sed expression
  mkdir -p sim/fault_ext; cp src/hazard.v src/regfile.v src/flopenrc.v sim/fault_ext/
  sed -i "$3" sim/fault_ext/$2
  if [ "${1:0:4}" != "none" ] && cmp -s src/$2 sim/fault_ext/$2; then echo "  (sed did not change $2)"; fi
  iverilog -g2005 -DLAB11 -o sim/fault_ext/sim tb/tb_lab.v $S sim/fault_ext/hazard.v sim/fault_ext/regfile.v sim/fault_ext/flopenrc.v || return
  r=""; for p in $PROGS; do
    if vvp -n sim/fault_ext/sim +dir=sim/$p 2>/dev/null | grep -q "^PASS"; then r="$r pass"; else r="$r FAIL"; fi
  done
  printf "%-44s%s\n" "$1" "$r"
}
printf "%-44s %s\n" "fault" "$PROGS"
fault "none (correct design)"                        hazard.v  's/x/x/'
fault "F1 ForwardAE: Writeback before Memory"        hazard.v  's/((rsE != 0) \& (rsE == WriteRegM) \& RegWriteM) ForwardAE = 2.b10;/((rsE != 0) \& (rsE == WriteRegW) \& RegWriteW) ForwardAE = 2'"'"'b01; else if ((rsE != 0) \& (rsE == WriteRegM) \& RegWriteM) ForwardAE = 2'"'"'b10;/'
fault "F2 no (rtE != 0) test in ForwardBE"           hazard.v  's/if      ((rtE != 0) \& /if      (/'
fault "F3 lwstall without MemtoRegE"                 hazard.v  's/((rsD == rtE) | (rtD == rtE)) \& MemtoRegE/((rsD == rtE) | (rtD == rtE)) \& RegWriteE/'
fault "F4 no FlushE on a stall"                      hazard.v  's/assign FlushE = lwstall | branchstall;/assign FlushE = 1'"'"'b0;/'
fault "F5 branch stall ignores loads in Memory"      hazard.v  's/| *$/;/; /BranchD \& MemtoRegM/d'
fault "F6 no ForwardAD"                              hazard.v  's/assign ForwardAD = .*/assign ForwardAD = 1'"'"'b0;/'
fault "F7 FlushD only for branches"                  hazard.v  's/assign FlushD = PCSrcD | JumpD;/assign FlushD = PCSrcD;/'
fault "F8 register file writes on the rising edge"   regfile.v 's/negedge clk/posedge clk/'
fault "F9 flopenrc: clear has priority over enable"  flopenrc.v 's/else if (en)/else if (clear) q <= 0; else if (en)/'
fault "F10 ForwardBD uses rsD instead of rtD"         hazard.v  's/assign ForwardBD = (rtD != 0) \& (rtD == WriteRegM) \& RegWriteM;/assign ForwardBD = (rsD != 0) \& (rsD == WriteRegM) \& RegWriteM;/'
