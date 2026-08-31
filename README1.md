# SAP-1 Computer (SystemVerilog)

Implementation of an educational **SAP-1** (Simple-As-Possible, stage 1) computer, based on the architecture described in *Digital Computer Electronics* (Malvino), written in SystemVerilog.

> ⚠️ Work in progress — see the [Known issues](#known-issues) section below.

## Architecture

The machine is built around a **shared 8-bit bus**, with each component connecting to it through a tri-state buffer (`z` when not active). Components:

| Module | File | Role |
|---|---|---|
| Program Counter | `ProgramCounter.sv` | Tracks the address of the next instruction (4 bits) |
| Memory Address Register (MAR) | `Memory_Address_Register.sv` | Holds the current address for RAM |
| RAM | `RAM.sv` | 16×8-bit memory (instructions + data) |
| Instruction Register (IR) | `InstructionRegister.sv` | Holds the current instruction; splits opcode (bits 7:4) from address (bits 3:0) |
| Accumulator (A) | `AccumulatorA.sv` | Main working register |
| Register B | `RegisterB.sv` | Second operand for the ALU |
| ALU (Adder/Subtractor) | `AdderSubtractor.sv` | Addition/subtraction between A and B |
| Output Register | `OutputRegister.sv` | Latch for the display |
| Controller | `Controller.sv` | State machine (T1–T6) that generates the control word |
| Top | `TOP.sv` | Wires all the modules together |
| Testbench | `TOP_tb.sv` | Basic simulation |

## Control word (12 bits)

`cp, ep, lm_n, ce_n, li_n, ei_n, la_n, ea, su, eu, lb_n, lo_n`

(`_n` suffix = active low)

| Signal | Description |
|---|---|
| `cp`   | Increment Program Counter |
| `ep`   | Enable PC → bus |
| `lm_n` | Load MAR |
| `ce_n` | Enable RAM → bus |
| `li_n` | Load Instruction Register |
| `ei_n` | Enable IR (address) → bus |
| `la_n` | Load Accumulator |
| `ea`   | Enable Accumulator → bus |
| `su`   | ALU: 1 = subtract, 0 = add |
| `eu`   | Enable ALU → bus |
| `lb_n` | Load Register B |
| `lo_n` | Load Output Register |

## Instruction set (implemented)

Instruction format: `[opcode 4 bits][address 4 bits]`

| Opcode | Mnemonic | Operation |
|---|---|---|
| `0000` | LDA addr | A ← RAM[addr] |
| `0001` | ADD addr | A ← A + RAM[addr] |
| `0010` | SUB addr | A ← A − RAM[addr] |
| `1110` | OUT      | OUT ← A |
| `1111` | HLT      | Halts execution *(see below)* |

## Execution cycle (T1–T6)

- **T1–T3**: Fetch (shared by all instructions) — PC → MAR, increment PC, RAM → IR.
- **T4–T6**: Execute — varies by opcode (see `Controller.sv`).

## Running the simulation

```bash
# example with Icarus Verilog
iverilog -g2012 -o sim TOP.sv TOP_tb.sv ProgramCounter.sv Memory_Address_Register.sv \
  RAM.sv InstructionRegister.sv AccumulatorA.sv RegisterB.sv AdderSubtractor.sv \
  OutputRegister.sv Controller.sv
vvp sim
```

(or the equivalent in Vivado/ModelSim — open `TOP_tb.sv` as the simulation top)

## Known issues

- **`bus_w` needs to be declared as `wire`, not `logic`, in `TOP.sv`.** Currently several modules (PC, Accumulator, ALU, RAM) drive the same bus as outputs, and `logic` only allows a single driver → compile error ("multiple drivers"/"illegal output port connection"). Fix: `wire [7:0] bus_w;` instead of `logic [7:0] bus_w;`.
- **HLT doesn't actually stop the machine yet** — see the proposed fix above / TODO in `Controller.sv`.

## TODO / ideas for extension

- [ ] Full HLT implementation
- [ ] Zero/Carry flags + conditional instructions (JZ, JC)
- [ ] Unconditional JMP
- [ ] ADI (add immediate)
- [ ] Automated assertions in the testbench (not just visual waveform checking)

## References

- Albert Paul Malvino — *Digital Computer Electronics* (included in the repo)