# Hazard 2 - Load-use: every load is followed directly by an instruction
# that needs the loaded value. No stall exists, so this relies on forwarding
# from Pipeline Register 2.
    addi x1, x0, 0x200       # base
    lw   x2, 0(x1)           # 17
    add  x3, x2, x2          # load -> rs1 and rs2       -> 34
    lw   x4, 4(x1)           # 9
    sub  x5, x3, x4          # load -> rs2               -> 25
    lw   x6, 8(x1)           # 0x210 (a pointer)
    lw   x7, 0(x6)           # load -> load address      -> 77
    lw   x8, 0(x1)
    sw   x8, 12(x1)          # load -> store data
    lw   x9, 12(x1)          # store then load same word -> 17
    lw   x10, 8(x1)
    sw   x4, 4(x10)          # load -> store address (0x214 <- 9)
    lw   x11, 0x14(x1)       # -> 9
    lb   x12, 0x18(x1)       # -128
    addi x13, x12, 1         # sign-extended byte forwarded -> -127
    lw   x14, 4(x1)
    beq  x14, x4, t1         # load -> branch (taken)
    addi x20, x0, 1          # must never run
t1: lw   x15, 0x1C(x1)       # address of 'back' (code address stored as data)
    jalr x16, 0(x15)         # load -> JALR base
    addi x20, x0, 2          # must never run
back:
    lhu  x17, 0x18(x1)
    srli x18, x17, 4         # halfword forwarded        -> 0x7F8
done: ebreak
    .org 0x200
_data:
    .word 17, 9, 0x210, 0
    .word 77, 0, 0x7F80, back
