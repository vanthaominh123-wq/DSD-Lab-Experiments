# loaduse_reorder.asm - Lab 10 check question 3: loaduse.asm with the five instructions after
#   lw $4, 0($1) reordered by hand so that the first load-use stall disappears
        addi $1, $0, 40       # $1 = 40 (base address)
        addi $2, $0, 123
        sw   $2, 0($1)        # [40] = 123
        addi $3, $0, -5
        sw   $3, 4($1)        # [44] = -5
        lw   $4, 0($1)        # $4 = 123
        lw   $6, 4($1)        # moved up: independent of $4
        addi $7, $0, 1        # moved up: independent
        add  $5, $4, $4       # $4 now 3 instructions after the load: forwarded from Writeback, no stall
        add  $8, $6, $7       # $6 2 after its load (from Writeback), $7 from Memory: no stall
        lw   $9, 0($1)        # from here on unchanged
        sw   $9, 8($1)        # store data depends on the load: STALL, [48] = 123
        lw   $10, 8($1)
        addi $11, $0, 44
        sw   $11, 12($1)
        lw   $12, 12($1)
        lw   $13, 0($12)      # STALL
        sub  $14, $10, $13
