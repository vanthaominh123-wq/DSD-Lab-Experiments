# myprog.asm - Lab 10 exercise: own program, sum = 4 + 3 + 2 + 1 with a loop
        addi $2, $0, 0        # sum = 0
        addi $3, $0, 4        # i = 4
loop:   add  $2, $2, $3       # sum = sum + i
        addi $3, $3, -1       # i = i - 1
        beq  $3, $0, done     # leave the loop when i = 0
        j    loop             # back to the top of the loop
done:   sw   $2, 84($0)       # mem[84] = 10
        lw   $5, 84($0)       # $5 = 10 (read back)
halt:   j    halt             # stop
