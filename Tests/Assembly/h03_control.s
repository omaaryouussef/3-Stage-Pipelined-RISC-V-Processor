# Hazard 3 - Control: the instruction right after every taken branch/jump
# is on the wrong path and must be cancelled (flush). It is chosen to be
# harmful if it runs: a store, a jump, a register write, a load, a branch.
    addi x1, x0, 0x200
    addi x2, x0, 1
    beq  x0, x0, a1
    sw   x2, 0(x1)           # wrong path: must not store
a1: jal  x0, a2
    jal  x0, bad             # wrong path: must not jump
a2: bne  x2, x0, a3
    addi x3, x0, 99          # wrong path: must not write
a3: blt  x0, x2, a4
    lw   x4, 4(x1)           # wrong path: must not load
a4: jal  x5, a5
    beq  x0, x0, bad         # wrong path: must not branch
a5: beq  x0, x0, a6          # branch to the very next instruction:
a6: addi x6, x0, 6           # it is cancelled once and fetched again -> runs once
    addi x7, x0, 5           # loop counter
    addi x8, x0, 0
loop:
    addi x8, x8, 3           # body: x8 += 3 (5 times -> 15)
    addi x7, x7, -1
    bne  x7, x0, loop        # backward branch, depends on previous instruction
    auipc x9, 0
    addi x9, x9, 16          # address of 'done'
    jalr x10, 0(x9)          # computed jump over 'bad'
bad: addi x20, x0, 1        # wrong path / must never run
done: ebreak
    .org 0x200
_data:
    .word 0, 0x55
