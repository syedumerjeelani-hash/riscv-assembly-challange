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

# Part 2 – Option A: Recursive Merge Sort (RARS)

## Description
This program implements recursive Merge Sort in RISC-V assembly. It divides an array into smaller subarrays, sorts them recursively, and merges the sorted parts in ascending order.

## Features
- Uses genuine recursion.
- Sorts signed integers, including negative values and duplicates.
- Uses a temporary array during the merge operation.
- Saves and restores the return address and callee-saved registers with stack frames.
- Demonstrates the algorithm with three test arrays.

## Function Interface
The `merge_sort` function accepts the following arguments:

| Register | Purpose |
|---|---|
| `a0` | Address of the original array |
| `a1` | Address of the temporary array |
| `a2` | Left index of the range to sort |
| `a3` | Right index of the range to sort |

The left and right indexes are inclusive. For example, an array of 10 elements is sorted by calling `merge_sort` with `a2 = 0` and `a3 = 9`.

## How to Run
1. Open `part2_merge_sort_rars.s` in RARS.
2. Click **Assemble**.
3. Click **Run** (or press F5).
4. Check the **Run I/O** console for the sorted arrays.

## Expected Output
```text
Test 1 - sorted array: -21 -7 -4 0 3 8 8 17 38 99
Test 2 - sorted array: 1 2 3 4 5
Test 3 - sorted array: -30 -15 -10 -5 -1 0 2 6 7 20 42 100
```

## Complexity
- **Time:** O(n log n)
- **Auxiliary space:** O(n) for the temporary array, in addition to the recursion stack.

**Simulator:** RARS  
**Architecture:** RISC-V RV32I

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
in RARS, save genuine screenshots showing each program's actual console output.
