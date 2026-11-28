# Test 6 - RV32M: all eight M instructions, divide by zero, MIN_INT / -1
    addi   x1, x0, -2
    addi   x2, x0, 3
    mul    x3, x1, x2
    mulh   x4, x1, x2
    mulhsu x5, x1, x2
    mulhu  x6, x1, x2
    div    x7, x1, x2
    divu   x8, x1, x2
    rem    x9, x1, x2
    remu   x10, x1, x2
    div    x11, x1, x0
    rem    x12, x1, x0
    lui    x13, 0x80000
    addi   x14, x0, -1
    div    x15, x13, x14
    rem    x16, x13, x14
done: ebreak
