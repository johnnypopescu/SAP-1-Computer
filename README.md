# SAP-1 Computer (SystemVerilog)

Implementare a unui computer educațional **SAP-1** (Simple-As-Possible, stage 1), după arhitectura descrisă în *Digital Computer Electronics* (Malvino), scrisă în SystemVerilog.

> ⚠️ Proiect în lucru — vezi secțiunea [Probleme cunoscute](#probleme-cunoscute) mai jos.

## Arhitectură

Mașina e organizată în jurul unei **magistrale (bus) comune de 8 biți**, la care fiecare componentă se conectează printr-un buffer tri-state (`z` când nu e activă). Componentele:

| Modul | Fișier | Rol |
|---|---|---|
| Program Counter | `ProgramCounter.sv` | Numără adresa următoarei instrucțiuni (4 biți) |
| Memory Address Register (MAR) | `Memory_Address_Register.sv` | Reține adresa curentă pentru RAM |
| RAM | `RAM.sv` | Memorie de 16×8 biți (instrucțiuni + date) |
| Instruction Register (IR) | `InstructionRegister.sv` | Reține instrucțiunea curentă; separă opcode (biți 7:4) de adresă (biți 3:0) |
| Accumulator (A) | `AccumulatorA.sv` | Registrul principal de lucru |
| Register B | `RegisterB.sv` | Operandul al doilea pentru ALU |
| ALU (Adder/Subtractor) | `AdderSubtractor.sv` | Adunare/scădere între A și B |
| Output Register | `OutputRegister.sv` | Latch pentru afișaj |
| Controller | `Controller.sv` | Automat de stări (T1–T6) care generează cuvântul de control |
| Top | `TOP.sv` | Interconectează toate modulele |
| Testbench | `TOP_tb.sv` | Simulare de bază |

## Cuvântul de control (12 biți)

`cp, ep, lm_n, ce_n, li_n, ei_n, la_n, ea, su, eu, lb_n, lo_n`

(sufixul `_n` = activ pe zero)

| Semnal | Descriere |
|---|---|
| `cp`   | Increment Program Counter |
| `ep`   | Enable PC → bus |
| `lm_n` | Load MAR |
| `ce_n` | Enable RAM → bus |
| `li_n` | Load Instruction Register |
| `ei_n` | Enable IR (adresă) → bus |
| `la_n` | Load Accumulator |
| `ea`   | Enable Accumulator → bus |
| `su`   | ALU: 1 = scădere, 0 = adunare |
| `eu`   | Enable ALU → bus |
| `lb_n` | Load Register B |
| `lo_n` | Load Output Register |

## Set de instrucțiuni (implementat)

Format instrucțiune: `[opcode 4 biți][adresă 4 biți]`

| Opcode | Mnemonic | Operație |
|---|---|---|
| `0000` | LDA addr | A ← RAM[addr] |
| `0001` | ADD addr | A ← A + RAM[addr] |
| `0010` | SUB addr | A ← A − RAM[addr] |
| `1110` | OUT      | OUT ← A |
| `1111` | HLT      | Oprește execuția *(vezi mai jos)* |

## Ciclul de execuție (T1–T6)

- **T1–T3**: Fetch (comun pentru toate instrucțiunile) — PC → MAR, incrementează PC, RAM → IR.
- **T4–T6**: Execute — variază în funcție de opcode (vezi `Controller.sv`).

## Cum rulezi simularea

```bash
# exemplu cu Icarus Verilog
iverilog -g2012 -o sim TOP.sv TOP_tb.sv ProgramCounter.sv Memory_Address_Register.sv \
  RAM.sv InstructionRegister.sv AccumulatorA.sv RegisterB.sv AdderSubstractor.sv \
  OutputRegister.sv Controller.sv
vvp sim
```

(sau echivalentul în Vivado/ModelSim — deschide `TOP_tb.sv` ca top de simulare)

## Probleme cunoscute

- **`bus_w` trebuie declarat `wire`, nu `logic`, în `TOP.sv`.** Momentan mai multe module (PC, Accumulator, ALU, RAM) conduc aceeași magistrală ca output, iar `logic` acceptă un singur driver → eroare de compilare ("multiple drivers"/"illegal output port connection"). Fix: `wire [7:0] bus_w;` în loc de `logic [7:0] bus_w;`.
- **HLT nu oprește încă mașina** — vezi propunerea de mai sus / TODO în `Controller.sv`.

## TODO / idei de extindere

- [ ] Implementare completă HLT
- [ ] Flag-uri Zero/Carry + instrucțiuni condiționale (JZ, JC)
- [ ] JMP necondiționat
- [ ] ADI (add immediate)
- [ ] Assertion-uri automate în testbench (nu doar waveform vizual)

## Referințe

- Albert Paul Malvino — *Digital Computer Electronics* (inclus în repo)
