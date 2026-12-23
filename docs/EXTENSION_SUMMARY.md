# RISC-V C Extension — Compressed Instructions

The **C extension** adds 16-bit compressed instruction encodings to the RISC-V instruction
set. Most ordinary RV32I/RV64I instructions are 32 bits long; the C extension provides
shorter encodings for common operations. A compressed instruction performs a familiar task
but occupies only half as many instruction bits in memory. The processor decodes it as part
of the normal instruction stream, so programmers can use the compact form without changing
the high-level behavior of their programs.

Examples of C-extension mnemonics include `C.NOP`, `C.ADDI`, `C.LI`, `C.MV`, `C.ADD`,
`C.LW`, `C.SW`, `C.J`, `C.BEQZ`, `C.BNEZ`, `C.JR`, `C.JALR`, and `C.EBREAK`. They cover
common operations such as moving values, adding immediates, loading and storing words,
branching, jumping, returning through a register, and generating a breakpoint. The compressed
formats do not encode every possible instruction/register combination; they are designed to
make frequently used patterns compact.

The main practical benefit is **code-size reduction**. Smaller instruction encodings can
reduce the amount of flash or memory needed by a program and reduce instruction-fetch traffic.
That is especially useful in microcontrollers, embedded systems, and other designs where
memory capacity, instruction-cache space, or fetch bandwidth is limited. It can also improve
energy efficiency because less instruction data may need to be fetched from memory.

The C extension does not replace the base ISA. It complements it: a program can contain both
16-bit compressed instructions and ordinary 32-bit instructions. The hardware must recognize
the instruction length while fetching and decoding the instruction stream. In systems with
C support, instruction alignment can be 16-bit rather than requiring every instruction to
start on a 4-byte boundary.

**In simple terms:** the C extension is a space-saving way to write common RISC-V operations.
It helps a processor store and fetch more program instructions using the same amount of
memory, which is particularly valuable in small embedded devices.
