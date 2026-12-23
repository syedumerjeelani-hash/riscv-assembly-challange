# MEDS Module 3 — RISC-V Assembly Grand Assignment (RARS version)

This repository contains a worked solution for Section 9 of the MEDS Module 3 assignment.
The assembly source files in this version are adapted for **RARS**.

> **Simulator note:** The Module 3 handout demonstrates Venus ECALL conventions, but RARS
> uses a different convention. In RARS, put the service number in `a7` and the argument (or
> return value) in `a0`. The `.s` files in this repository consistently use the RARS convention.
> Section 9 of the handout explicitly mentions Venus, so confirm with your instructor whether
> RARS screenshots are acceptable if the marking instructions require Venus specifically.

## Files

```text
riscv-assembly-challenge/
├── README.md
├── .gitignore
├── part1_array_ops.s
├── part2_recursion.s
├── part3_encoding.s
├── screenshots/
│   └── README.md
└── docs/
    ├── ENCODING_WORKSHEET.md
    ├── PRIVILEGED_SUMMARY.md
    └── EXTENSION_SUMMARY.md
```

## RARS ECALL reference used by these programs

| Operation | `a7` service | Argument / result |
|---|---:|---|
| Print integer | 1 | `a0` = integer to print |
| Print string | 4 | `a0` = address of null-terminated string |
| Read integer | 5 | result returned in `a0` |
| Exit | 10 | no argument |
| Print character | 11 | `a0` = character code |

Example:

```asm
li a0, 42
li a7, 1
ecall
```

Run each `.s` file separately because each file contains its own `main` label.

## How to run

1. Open RARS.
2. Open one `.s` file at a time.
3. Assemble the file. Fix any reported syntax errors before running.
4. Run the program and inspect the console output.
5. Use **Step** to inspect function calls, the stack pointer, saved registers, and return values.
6. Capture actual screenshots of the RARS console and save them in `screenshots/`.

## Part 1 — Array processing

Input array:

```text
[7, -3, 15, -8, 0, 22, -1, 5, -12, 9, 4, -6]
```

Expected output values:

| Operation | Expected result |
|---|---:|
| `sum_array` | `32` |
| `find_min` | `-12` |
| `find_max` | `22` |
| `count_negative` | `5` |
| Bonus `selection_sort` | `[-12, -8, -6, -3, -1, 0, 4, 5, 7, 9, 15, 22]` |

Each required function accepts `a0 = array address`, `a1 = element count`, and returns its
result in `a0`. The functions use caller-saved temporary registers and do not modify any
callee-saved `s` register.

## Part 2 — Recursive algorithms

The required option implemented is **recursive Fibonacci with memoization**. The program
prints `fib(5) = 5`, `fib(10) = 55`, and `fib(20) = 6765`.

The +5 bonus is also implemented: **Tower of Hanoi**. It runs for 1, 2, and 3 disks and
prints every move. Both algorithms make genuine recursive calls and save `ra` and every used
callee-saved register in a 16-byte-aligned stack frame.

## Part 3 — Instruction encoding and decoder

The six instruction words are stored in `instructions` in `part3_encoding.s`. The decoder
uses right shifts and masks to print the opcode and raw bit slices `[11:7]`, `[19:15]`, and
`[14:12]`. The +3 bonus is included: it also prints the mnemonic for the six selected
instructions.

**Interpretation note:** These bit positions do not always represent the same semantic fields.
For example, in S- and B-type instructions, `[11:7]` is part of the immediate, not a
 destination register. The worksheet explains this distinction.

## Written deliverables

- `docs/ENCODING_WORKSHEET.md` — six binary encodings and their hexadecimal words.
- `docs/PRIVILEGED_SUMMARY.md` — summary based on Privileged Architecture Sections 3.1–3.4,
  with privilege-level background from Section 1.2.
- `docs/EXTENSION_SUMMARY.md` — summary of the C (compressed) extension.

## Screenshots

The screenshot folder contains a checklist, not fabricated images. After running the programs
in RARS, save genuine screenshots showing each program's actual console output. For Part 2,
show all three Fibonacci results and the Hanoi outputs for N = 1, 2, and 3.
