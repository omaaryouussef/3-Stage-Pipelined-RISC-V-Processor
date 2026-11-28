# Test 8 - Branches: all six types, signed/unsigned, taken and not taken
    addi x1, x0, -1
    addi x2, x0, 1
    addi x3, x0, 0
    beq  x1, x1, L1
    addi x3, x3, 1
L1: bne  x1, x2, L2
    addi x3, x3, 2
L2: blt  x1, x2, L3
    addi x3, x3, 4
L3: bge  x2, x1, L4
    addi x3, x3, 8
L4: bltu x2, x1, L5
    addi x3, x3, 16
L5: bgeu x1, x2, L6
    addi x3, x3, 32
L6: beq  x1, x2, L7
    addi x3, x3, 64
L7: bne  x1, x1, L8
    addi x3, x3, 128
L8: jal  x0, done
done: ebreak
