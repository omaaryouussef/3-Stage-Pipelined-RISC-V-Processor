# Test 14 - Instructions treated as NOP: ECALL, FENCE, FENCE.TSO, PAUSE,
# a FENCE with rd != 0, and an unknown opcode. None may write a register.
    addi x1, x0, 1
    ecall
    addi x1, x1, 1
    .word 0x0FF0000F         # fence iorw, iorw
    addi x1, x1, 1
    .word 0x8330000F         # fence.tso
    addi x1, x1, 1
    .word 0x0100000F         # pause
    addi x1, x1, 1
    .word 0x0FF00F8F         # fence with rd = x31 (rd must be ignored)
    .word 0x000002FB         # unknown opcode 0x7B with rd = x5
    addi x2, x1, 0           # 5
done: ebreak
