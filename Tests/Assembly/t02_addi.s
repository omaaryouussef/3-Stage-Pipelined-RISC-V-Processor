# Test 2 - I-type ADDI: 12-bit immediate extremes, sign extension, wraparound
    addi x1, x0, 2047
    addi x2, x1, -2048
    addi x3, x2, 1
    addi x4, x0, -1
    addi x5, x4, 1
done: ebreak
