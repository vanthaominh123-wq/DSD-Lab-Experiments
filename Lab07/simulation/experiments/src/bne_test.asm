# bne_test.asm - Lab 12 exercise 3: test program for the bne extension (assemble with --ext)
        addi $1, $0, 0        # sum = 0
        addi $2, $0, 5        # i = 5
loop:   add  $1, $1, $2       # sum = sum + i
        addi $2, $2, -1       # i = i - 1  (still in Execute when bne is decoded: branch stall)
        bne  $2, $0, loop     # taken 4 times, not taken once
        sw   $1, 60($0)       # [60] = 15
        lw   $3, 60($0)       # $3 = 15
        bne  $3, $1, bad      # lw 1 before bne: two stall cycles; equal -> not taken
        addi $4, $0, 7        # $4 = 7
        bne  $4, $0, good     # $4 from Memory (ForwardAD after a stall); taken
bad:    addi $5, $0, 1        # wrong path: flushed (would make $5 = 1)
good:   beq  $4, $0, bad      # beq still works: not taken
        sw   $4, 84($0)       # [84] = 7
end:    j    end
