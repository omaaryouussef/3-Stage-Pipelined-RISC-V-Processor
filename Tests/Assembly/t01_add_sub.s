# Test 1 - R-type ADD and SUB: positive/negative, zero, signed overflow, wraparound
    addi x1, x0, 7
    addi x2, x0, -7
    add  x3, x1, x2
    sub  x4, x0, x1
    lui  x5, 0x80000
    sub  x6, x5, x1
    add  x7, x5, x5
done: ebreak
