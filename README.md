# Pipelined RV32IM Processor

A 3-stage pipelined RISC-V processor that implements the RV32I base integer instructions and the RV32M multiply and divide extension. It runs in Vivado behavioural simulation and on a Digilent Nexys A7-100T, with a hand-operated clock and a four-digit seven-segment display.

The written report is `Report.pdf`. The datapath drawing, with the same signal names as the Verilog, is `Pipelined_Datapath.png` (source: `Pipelined_Datapath.excalidraw`).

## Pipeline

One instruction is issued every cycle of `slwClk`. `ClockDivider` toggles `slwClk` on each rising edge of the processor clock, so a pipeline cycle is two clock edges. The first half (`slwClk` = 1) is called C0 and the second half (`slwClk` = 0) is C1.

| Stage | What happens |
| --- | --- |
| **[IF ID]** | In C0 the PC addresses memory and the instruction is captured in the IF/ID register at the end of C0. In C1 the control unit decodes it, the register file reads `rs1` and `rs2`, and `ImmGen` builds the immediate. A NOP mux turns `FENCE`, `ECALL`, `PAUSE`, and unknown opcodes into `addi x0, x0, 0`. A flush mux can zero the 13 control bits. Everything is latched into Pipeline Register 1 at the end of C1. |
| **[EX M]** | Two forwarding muxes pick each operand from Pipeline Register 1 or from the value being written back. The ALU computes the result. The branch unit decides branches from the ALU flags (zero, carry, overflow, sign). The next PC is `PC+4`, `PC+immediate`, `(rs1+immediate)` with bit 0 cleared, or the held PC after `EBREAK`. In C1 the memory is addressed by the ALU result: loads are sign- or zero-extended, and stores are written with byte enables at the end of C1. |
| **[WB]** | A 4-input mux selects the ALU result, `PC+4` (`JAL` / `JALR`), the loaded data, or the immediate (`LUI`). The register file writes it on the falling edge of `slwClk`, in the middle of the cycle. |

`ECALL`, `FENCE`, `FENCE.TSO`, and `PAUSE` run as NOPs. `EBREAK` sets a `halted` flag, holds the PC, and flushes everything after it.

## Memory and the register file

One single-ported, byte-addressable 4 KB memory holds both instructions and data (`Memory.v`, `ADDR_BITS = 12`). The read is combinational. `fetchPhase` copies `slwClk` on each falling edge of the processor clock and selects the address:

- second half of C0: the PC, so the IF/ID register can capture the instruction at the end of C0
- second half of C1: the ALU result, so Pipeline Register 2 can capture load data at the end of C1

The address never changes on an edge where the memory output is captured, so fetch and load/store share the one port with no stall.

The register file is written on the inverted `slwClk` (end of C0) and read in C1. An instruction two places behind a write therefore sees the new value from the register file itself.

## Hazards

The pipeline never stalls. There is no hazard-detection unit.

| Hazard | Resolution | Penalty |
| --- | --- | --- |
| Fetch and load/store need the same memory port | `fetchPhase` gives each its own half-cycle | 0 |
| [WB] writes a register that [IF ID] reads | Split-cycle register file | 0 |
| RAW between neighbouring instructions, including load-use | `ForwardingUnit` compares the [EX M] source registers with the [WB] destination and forwards the write-back mux output. `x0` is never forwarded. `ForwardB` also feeds store data. | 0 |
| Taken branch, `JAL`, or `JALR` | Static predict-not-taken. The branch unit resolves the branch in [EX M]. `flush` zeroes the 13 control bits of the instruction already in [IF ID], so it becomes a bubble. The PC loads the target on the same edge. | 1 cycle |
| `EBREAK` | Hold the PC and flush | processor stops |

A load reads memory in C1 of [EX M] and the data is captured in Pipeline Register 2. The dependent instruction reaches [EX M] on the next cycle, which is exactly when the load is in [WB], so the loaded value is forwarded like any other result.

## Instructions

`ControlUnit` decodes the opcode. `ALUControl` selects the operation from `ALUOp`, `funct3`, and `funct7`.

RV32I arithmetic and logic: `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND`, and the matching I-type forms, plus `LUI` and `AUIPC`.

Loads and stores: `LB`, `LH`, `LW`, `LBU`, `LHU`, `SB`, `SH`, `SW`.

Control: `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`, `JAL`, `JALR`.

RV32M (`opcode` 51, `funct7` = 1): `MUL`, `MULH`, `MULHSU`, `MULHU`, `DIV`, `DIVU`, `REM`, `REMU`.

## Repository layout

```
Report.pdf                  project report
Pipelined_Datapath.png      datapath figure
Pipelined_Datapath.excalidraw
Tests/Assembly/             the 17 assembly programs
Tests/*.mem                 assembled memory images (one 32-bit word per line)
Tests/Test_traces.xlsx      register state after every instruction
Tests/program.mem           image the processor loads
Verilog/Pipelined_RiscV_Project.xpr
Verilog/.../sources_1/new/  RTL
Verilog/.../sim_1/new/      FullDatapath_tb
Verilog/.../constrs_1/new/  Nexys A7 pin constraints
```

Vivado's cache, runs, simulation output, bitstreams, and logs are gitignored. Opening the `.xpr` regenerates them.

| RTL file | Role |
| --- | --- |
| `FullDatapath.v` | Pipeline, flush, next-PC select, LED and display muxes |
| `DatapathOnBoard.v` | Top for the board: `DataPathOnBoardP` |
| `ControlUnit.v`, `ALUControl.v`, `ALU.v` | Decode and execute |
| `ForwardingUnit.v`, `BranchUnit.v` | Data and control hazards |
| `Memory.v`, `LoadStoreUnit.v`, `LoadExtend.v` | Unified memory and byte/halfword access |
| `RegisterFile.v`, `ImmGen.v`, `PC.v`, `N_Bit_Register.v` | State |
| `ClockDivider.v` | `clk` to `slwClk` |
| `Four_Digit_Seven_Segment_Driver_Optimized.v` | Display, refreshed from the 100 MHz board clock |

## Tests

Seventeen programs cover the instruction set and the three hazard classes. Each one starts at address 0 and ends with `EBREAK`. Data lives in the same memory image, at `0x040` or `0x200`. All 17 pass in behavioural simulation. `Tests/Test_traces.xlsx` records the register state after every instruction.

| Program | What it checks |
| --- | --- |
| `t01_add_sub` | `ADD` / `SUB`: signs, zero, overflow, wraparound |
| `t02_addi` | `ADDI`: immediate extremes and sign extension |
| `t03_shifts_r` | R-type shifts, including amounts above 31 (only the low 5 bits count) |
| `t04_shifts_i` | I-type shifts, logical versus arithmetic |
| `t05_jal_jalr` | Link values, skipped instructions, `JALR` clears bit 0 |
| `t06_rv32m` | All eight M instructions, divide by zero, `MIN_INT / -1` |
| `t07_lui_auipc` | U-immediate placement; `AUIPC` adds its own PC |
| `t08_branches` | All six branches, signed and unsigned, taken and not taken |
| `t09_loads` | `LB`, `LBU`, `LH`, `LHU`, `LW`, extension, little-endian |
| `t10_stores` | `SB`, `SH`, `SW`, partial overwrite, read back |
| `t11_nop_ebreak` | `FENCE` as a NOP; `EBREAK` freezes the PC |
| `t12_logic_r` | `SLT`, `SLTU`, `XOR`, `OR`, `AND` |
| `t13_logic_i` | `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI` |
| `t14_nops` | `ECALL`, `FENCE`, `FENCE.TSO`, `PAUSE`, unknown opcode: none write a register |
| `h01_forwarding` | Every instruction uses the result of the one before it |
| `h02_load_use` | Every load is used by the next instruction, with no stall |
| `h03_control` | The instruction after every taken branch or jump must be flushed |

To run one of them, copy its `.mem` file over `Tests/program.mem`. `Memory.v` loads that image through the `INIT_FILE` parameter, which is currently an absolute path on the machine that built the project. Point it at your local `Tests/program.mem` before simulating. `FullDatapath_tb` resets the core, runs for 2000 ns, and prints the register file and the word stored at `0x20C`.

## FPGA

Target board: Nexys A7-100T (`digilentinc.com:nexys-a7-100t:part0:1.3`). The top module is `DataPathOnBoardP`.

The 100 MHz oscillator (pin E3) only refreshes the seven-segment display. The processor itself is clocked by hand from SW0. The display shows a 13-bit value in decimal.

| Input | Pin / switch | Function |
| --- | --- | --- |
| `clk` | E3 | 100 MHz, display refresh |
| `rclk` | SW0 (J15) | Manual processor clock. Flip down, then up, for one edge. |
| `rst` | SW1 (L16) | Processor reset. Up holds reset. |
| `ledSel` | SW2–SW3 | Which 16-bit group the LEDs show. SW2 is bit 0. |
| `ssdSel` | SW4–SW7 | Which value the display shows. SW4 is bit 0. |

LED select (`ledSel`):

| SW3 SW2 | LEDs |
| --- | --- |
| 00 | `Inst[15:0]`, the instruction after the NOP mux |
| 01 | `Inst[31:16]` |
| 10 | Decode-stage controls: branch, ebreak, AUIPC, LUI, JAL, JALR, nop, MemRead, MemWrite, ALUSrc1, ALUSrc2, RegWrite, ALUOp, wbSrc, flush |
| 11 | Execute-stage controls, including `ForwardA`, `ForwardB`, and the branch result |

During C0 the IF/ID register still holds the instruction that has just moved into [EX M]. It captures the newly fetched word only at the end of C0. With SW2 and SW3 down, a photo taken in C0 therefore shows the instruction that is in [EX M], while the display can show the result being written back.

Display select (`ssdSel`), low 13 bits of:

| SW7–SW4 | Value |
| --- | --- |
| 0000 | PC |
| 0001 | PC + 4 |
| 0010 | Branch / JAL target |
| 0011 | Next PC |
| 0100 | rs1 read into [EX M] |
| 0101 | rs2 read into [EX M] |
| 0110 | Write-back data |
| 0111 | Immediate |
| 1000 | ALU operand 1 |
| 1001 | ALU operand 2 |
| 1010 | ALU result |
| 1011 | Load data |
| 1100 | Instruction being decoded |

The board walk-through in section 4 of the report uses SW1 down (running), SW0 as the manual clock, SW3 and SW2 down (low half of the instruction on the LEDs), and SW6 and SW5 up (`ssdSel` = 0110, write-back data on the display).
