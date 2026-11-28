# Test 10 - Stores: SB, SH, SW, partial overwrite, store zero, read back
    addi x1, x0, 64
    addi x2, x0, -1
    sw   x2, 0(x1)
    addi x3, x0, 18
    sb   x3, 1(x1)
    addi x4, x0, 837
    sh   x4, 2(x1)
    lw   x5, 0(x1)
    sw   x0, 4(x1)
    lw   x6, 4(x1)
done: ebreak
    .org 64
_data:
    .word 0, 0
