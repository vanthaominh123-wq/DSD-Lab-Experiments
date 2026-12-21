# bonus.asm - additional exercises 1 - 3: andi, slti, lui, jal, jr   (Van Thao Minh, EEEEIU22097)
#   assemble with: python3 extra/mipsasm_ext.py extra/bonus.asm   (the copy of mipsasm.py with lui)
        lui  $s0, 0x1234         # $s0 = 0x12340000
        ori  $s0, $s0, 0x5678    # $s0 = 0x12345678   (lui + ori loads a 32-bit constant)
        andi $t0, $s0, 0xFF00    # zero-extended mask: $t0 = 0x00005600
        andi $t1, $s0, 0xF0F0    # $t1 = 0x00005070  (sign extension would keep 0x1230 in the upper half)
        slti $t2, $t0, 0x6000    # 0x5600 < 0x6000           -> $t2 = 1
        slti $t3, $s0, -1        # 0x12345678 < -1 (signed)   -> $t3 = 0
        addi $t4, $zero, -5
        slti $t5, $t4, -4        # -5 < -4                    -> $t5 = 1
        addi $a0, $zero, 5       # argument n = 5
        jal  sum                 # call: $ra = return address, $v0 = 1 + ... + n
        sw   $v0, 0($zero)       # mem[0] = 15
        addi $a0, $zero, 10
        jal  sum                 # second call from another address
        sw   $v0, 4($zero)       # mem[4] = 55
        sw   $s0, 8($zero)       # mem[8] = 0x12345678
        sw   $t1, 12($zero)      # mem[12] = 0x5070
        add  $t6, $t2, $t5       # 1 + 1 = 2
        sw   $t6, 16($zero)      # mem[16] = 2
end:    j    end
sum:    addi $v0, $zero, 0       # subroutine sum(n)
loop:   beq  $a0, $zero, ret
        add  $v0, $v0, $a0
        addi $a0, $a0, -1
        j    loop
ret:    jr   $ra                 # return
