# RISC-V Privileged Architecture — Summary

## Why privilege levels exist

A processor does not let every program control the whole machine. RISC-V defines three main
privilege levels: **Machine (M)**, **Supervisor (S)**, and **User (U)**. M-mode is the highest
level and is mandatory; it normally runs trusted firmware and has low-level access to the
machine. S-mode is intended for an operating-system kernel, while U-mode is intended for
ordinary applications. A small embedded implementation may provide only M-mode, or M and U;
a system running a Unix-like operating system commonly uses M, S, and U. A less-privileged
program attempting a forbidden operation causes an exception, which can transfer control to
a more-privileged trap handler.

## Important machine CSRs

A **CSR** (Control and Status Register) is a special processor register used to control or
observe privileged processor state.

- **`mstatus`** records and controls important machine state. Among its key fields are `MIE`
  (global machine interrupt enable), `MPIE` (the saved previous value of `MIE`), and `MPP`
  (the privilege mode active before a trap into M-mode). On trap entry, the old `MIE` value is
  copied to `MPIE`, `MIE` is cleared, and `MPP` records the previous privilege mode. This
  allows the processor to enter the handler with machine interrupts disabled while preserving
  the information needed to return.
- **`mtvec`** holds the machine trap-handler base address and a mode bit. In **Direct** mode,
  all traps enter at `BASE`. In **Vectored** mode, synchronous exceptions still enter at
  `BASE`, while an interrupt with cause number `i` enters at `BASE + 4*i`.
- **`mepc`** stores the virtual address of the instruction that was interrupted or caused the
  exception. It is the return location used by `MRET`.
- **`mcause`** identifies why the trap happened. Its top bit indicates whether the event was
  an interrupt; the remaining cause-code field identifies the particular interrupt or
  exception (for example, an illegal instruction or an environment call).
- **`mtval`** can provide extra information about a trap, such as the virtual address involved
  in a memory fault. Depending on the exception and implementation, it can instead contain
  zero.
- **`mie`** contains individual interrupt-enable bits, while **`mip`** records pending
  interrupts. For example, `MTIE` enables machine-timer interrupts and `MTIP` indicates a
  pending machine-timer interrupt.
- **`medeleg`** and **`mideleg`** let M-mode delegate selected exceptions and interrupts to
  S-mode when S-mode is implemented. Without delegation, traps are handled in M-mode.

## Trap handling: what happens?

A trap is a controlled change of execution caused by an exception (a synchronous event, such
as an illegal instruction) or an interrupt (an asynchronous event, such as a timer interrupt).
A typical machine-mode trap follows this sequence:

1. The processor detects an exception or an enabled interrupt. Delegation settings determine
   whether a lower-level trap handler may handle it; otherwise it is directed to M-mode.
2. On entry to M-mode, hardware records the interrupted/faulting instruction address in
   `mepc`, writes the reason to `mcause`, and may write additional information to `mtval`.
   It updates the interrupt/privilege stack fields in `mstatus` and transfers the PC to the
   address selected by `mtvec`.
3. The trap handler saves any general-purpose registers it needs, reads the CSRs to identify
   the event, and performs the required service or recovery. It must preserve the state needed
   to resume the interrupted program.
4. The handler executes **`MRET`**. The instruction restores the previous privilege level and
   interrupt-enable state from `MPP` and `MPIE`, then loads the PC from `mepc`.

## Other machine-level mechanisms

The machine timer uses memory-mapped registers **`mtime`** and **`mtimecmp`** (they are not
CSRs). `mtime` is a 64-bit real-time counter. A machine-timer interrupt becomes pending when
`mtime` is greater than or equal to `mtimecmp`; software normally moves `mtimecmp` forward
to clear the condition. The interrupt is serviced only when the relevant interrupt-enable
conditions are satisfied.

The privileged instructions in this part of the specification include **`ECALL`**, which
requests service from the execution environment and raises an exception identifying the
originating privilege mode; **`EBREAK`**, which raises a breakpoint exception for debugger
use; **`MRET`**, which returns from an M-mode trap; and **`WFI`**, which tells the hart it may
wait until an interrupt-related event needs attention. An implementation is permitted to
resume from `WFI` for other reasons, and may even implement it as a no-op.

After reset, the hart starts in M-mode. The specification sets important reset state such as
clearing `mstatus.MIE` and `mstatus.MPRV`; the reset PC is an implementation-defined reset
vector, and `mcause` records the reset cause.

**In simple terms:** privilege levels create boundaries between applications, the OS, and
firmware. CSRs remember where a trap came from and why it happened. The trap handler deals
with the event, and `MRET` restores execution to the saved location.
