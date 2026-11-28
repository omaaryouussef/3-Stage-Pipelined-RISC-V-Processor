# Test 9 - Loads: LB, LBU, LH, LHU, LW, signed/unsigned extension, little-endian
    addi x1, x0, 64
    lb   x2, 2(x1)
    lbu  x3, 2(x1)
    lh   x4, 2(x1)
    lhu  x5, 2(x1)
    lw   x6, 0(x1)
    lb   x7, 0(x1)
    lbu  x8, 1(x1)
done: ebreak
    .org 64
_data:
    .byte 1, 127, 255, 128
