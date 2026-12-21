# t5_f2f5.asm - Lab 12 exercise 1: a new test program that detects F2 and F5
#   F2 (no rtE != 0 test in ForwardBE): an instruction writes $0 and the next one reads rt = $0
#   F5 (branch stall ignores a lw in Memory): a lw two instructions before a beq that uses it
        addi $1, $0, 40       # base address
        addi $2, $0, 5
        sw   $2, 0($1)        # [40] = 5
        addi $0, $0, 77       # write to $0: RegWriteM = 1, WriteRegM = 0 in the next cycle
        or   $3, $2, $0       # rtE = 0 = WriteRegM: must NOT forward 77; $3 = 5 (F2 gives 0x4D)
        add  $8, $0, $2       # rsE = 0 = WriteRegW of the addi $0: $0 is never forwarded; $8 = 5
        lw   $4, 0($1)        # $4 = 5
        addi $5, $0, 1        # independent instruction between the load and the branch
        beq  $4, $2, taken    # lw in Memory: branch stall needed (F5 compares a stale $4); taken
        addi $6, $0, 1        # wrong path: flushed
taken:  addi $7, $3, 4        # $7 = 9
        sw   $7, 4($1)        # [44] = 9
        sw   $3, 8($1)        # [48] = 5
end:    j    end
