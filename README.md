# Project 1 — 4-Bit ALU Design (Verilog)

A combinational 4-bit arithmetic logic unit. It receives 4-bit `a` and `b` inputs and a 2-bit `op` selector; it returns a 4-bit `result` and three flags.

## Opcode map

| `op` | Meaning | `result` |
|---|---|---|
| `00` | ADD | `(a + b) mod 16` |
| `01` | SUB | `(a - b) mod 16` |
| `10` | AND | `a & b` |
| `11` | OR | `a \| b` |

## Flags

- `zero`: 1 when the **4-bit result** is zero.
- `carry_out`: on ADD, 1 if the unsigned sum exceeds 15; on SUB, 1 if subtraction **does not borrow** (`a >= b`). For AND/OR it is 0.
- `overflow`: on ADD/SUB, 1 if the mathematical **signed two's-complement** result cannot be represented in 4 bits (-8 through +7); for AND/OR it is 0.

Examples: 15+1 -> result 0, carry 1, overflow 0; 7+1 -> result 8, carry 0, overflow 1; 0-1 -> result 15, carry 0, overflow 0.

## Installation and usage

On Ubuntu or WSL Ubuntu, install `sudo apt-get install -y iverilog make` (after `sudo apt-get update`). From this directory, run `make test`. To save a VCD waveform run `make waves`; optionally inspect it using GTKWave. GitHub Actions runs the HDL simulator on each push.

**Verification note:** The included self-checking Verilog testbench must be run on an installed simulator to establish that the hardware RTL passes.


## Verification

The self-checking testbench ([`tb_alu4.v`](tb_alu4.v)) applies all 1,024 combinations of 16 values for `a`, 16 for `b`, and 4 opcodes; it compares result, zero, carry, and overflow on every case. Any mismatch causes a non-zero simulator exit.

From this standalone project folder:

```bash
make test
make waves                  # optionally generate waveform files
# gtkwave build/alu4.vcd   # only if GTKWave is installed
```

The design is purely combinational (no clock or reset). `always @*` with defaults ensures no latches are inferred.
