# myprog.asm - Lab 11 own program: sum = 1 + 2 + ... + 10 with a loop, then store and reload
        addi $1, $0, 0        # sum = 0
        addi $2, $0, 1        # i = 1
        addi $3, $0, 11       # limit
loop:   add  $1, $1, $2       # sum = sum + i         (forwarding from Memory / Writeback)
        addi $2, $2, 1        # i = i + 1
        beq  $2, $3, done     # $2 still in Execute: branch stall, then ForwardBD
        j    loop             # jump: one flushed instruction
done:   sw   $1, 64($0)       # [64] = 55
        lw   $4, 64($0)       # $4 = 55
        beq  $4, $1, ok       # $4 loaded one instruction earlier: two branch-stall cycles
        addi $5, $0, 1        # wrong path (flushed, never written)
ok:     addi $6, $4, -55      # $6 = 0
        sw   $6, 68($0)       # [68] = 0
end:    j    end
