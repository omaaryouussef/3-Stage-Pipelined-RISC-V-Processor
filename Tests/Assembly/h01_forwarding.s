# Hazard 1 - Forwarding (back-to-back RAW). Every instruction uses the
# result of the one right before it.
    addi x1, x0, 5
    addi x2, x1, 3           # rs1 from previous            -> 8
    sub  x3, x0, x2          # rs2 from previous            -> -8
    add  x4, x3, x3          # rs1 and rs2 from previous    -> -16
    add  x4, x4, x2          # rd == rs1, chain             -> -8
    add  x4, x4, x4          # chain                        -> -16
    xor  x5, x4, x1          # distance 2 (x1) + distance 1 -> -16 ^ 5
    addi x0, x0, 99          # write x0 ...
    add  x6, x0, x0          # ... must still read 0
    addi x7, x0, 0x200       # base address
    sw   x2, 0(x7)           # base forwarded (store address)
    addi x8, x0, -1
    sw   x8, 4(x7)           # store DATA forwarded
    lw   x9, 4(x7)           # -> -1
    addi x10, x0, 3
    beq  x10, x0, bad        # branch operand forwarded (not taken)
    addi x11, x0, 3
    beq  x11, x10, ok1       # branch operand forwarded (taken)
bad: addi x20, x0, 1        # must never run
ok1: auipc x12, 0
    addi x12, x12, 16        # AUIPC result forwarded
    jalr x13, 0(x12)         # JALR base forwarded -> jumps to 'ok2'
    addi x20, x0, 2          # must never run
ok2: lui  x14, 0x12345
    addi x14, x14, 0x678     # LUI result forwarded
    jal  x15, ok3
ok3: addi x16, x15, 4        # JAL link forwarded
    mul  x17, x16, x1        # MUL operand forwarded
    div  x18, x17, x1        # DIV operand forwarded
done: ebreak
    .org 0x200
_data:
    .word 0, 0
