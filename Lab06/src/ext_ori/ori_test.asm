# ori_test.asm - Lab 12 directed test of ori (zero-extended immediate, OR in the ALU)
main:   addi $2, $0, -1        # $2 = 0xFFFFFFFF
        ori  $3, $0, 0xFFFF    # $3 = 0x0000FFFF  (zero-extended! sign extension would give 0xFFFFFFFF)
        ori  $4, $2, 0         # $4 = 0xFFFFFFFF  (OR with 0 keeps rs)
        ori  $5, $0, 0x8000    # $5 = 0x00008000  (bit 15 = 1 but the result is positive)
        addi $6, $0, 0x50      # $6 = 0x50
        ori  $6, $6, 0x0A      # $6 = 0x5A
        ori  $9, $6, 0x0F      # $9 = 0x5F  (OR; an ADD would give 0x69)
        ori  $0, $0, 0x1234    # writing $0 must have no effect
        slt  $7, $0, $5        # $7 = 1  (0x8000 > 0 as a signed number)
        beq  $7, $0, halt      # not taken
        sw   $3, 80($0)        # mem[80] = 0x0000FFFF
        ori  $8, $7, 6         # $8 = 1 | 6 = 7
        sw   $8, 84($0)        # mem[84] = 7  -> done LED on the board
halt:   j    halt              # stop
