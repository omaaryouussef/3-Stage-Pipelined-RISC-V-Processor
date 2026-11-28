# Test 5 - JAL and JALR: link values, skipped instructions, JALR clears bit 0
    addi x1, x0, 1
    jal  x5, target
    addi x1, x1, 100
target:
    addi x2, x0, 25
    jalr x6, 0(x2)
    addi x1, x1, 100
    addi x1, x1, 2
    addi x3, x5, 0
    addi x4, x6, 0
done: ebreak
