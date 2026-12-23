# ============================================================
# MEDS Module 3 - Grand Assignment, Part 3
# Six-format instruction field extractor + mnemonic bonus
# Target simulator: RARS
# RARS ECALL convention: a7 = service number, a0 = argument
# ============================================================

.data
.align 2
instructions:
    .word 0x007302B3       # R: add  x5, x6, x7
    .word 0xFF448413       # I: addi x8, x9, -12
    .word 0x00A5AA23       # S: sw   x10, 20(x11)
    .word 0x00D60863       # B: beq  x12, x13, +16
    .word 0x12345737       # U: lui  x14, 0x12345
    .word 0x020000EF       # J: jal  x1, +32

msg_header:    .asciz "\n--- RISC-V Instruction Decoder ---\n"
msg_number:    .asciz "Instruction #"
msg_opcode:    .asciz "  opcode = "
msg_rd:        .asciz "  rd / raw bits[11:7] = "
msg_rs1:       .asciz "  rs1 / raw bits[19:15] = "
msg_funct3:    .asciz "  funct3 / raw bits[14:12] = "
msg_mnemonic:  .asciz "  mnemonic = "
newline:       .asciz "\n"

mn_add:        .asciz "add\n"
mn_addi:       .asciz "addi\n"
mn_sw:         .asciz "sw\n"
mn_beq:        .asciz "beq\n"
mn_lui:        .asciz "lui\n"
mn_jal:        .asciz "jal\n"
mn_unknown:    .asciz "unknown\n"

.text
.globl main

main:
    la   a0, msg_header
    li   a7, 4
    ecall

    la   s0, instructions       # pointer to next encoded word
    li   s1, 6                  # six instructions to decode
    li   s2, 1                  # display index starts at one

decode_loop:
    beq  s1, zero, decode_exit

    lw   t3, 0(s0)              # t3 = 32-bit instruction word
    addi s0, s0, 4

    # Extract the requested bit slices with shift-and-mask.
    andi t4, t3, 0x7F           # opcode = instruction[6:0]

    srli t5, t3, 7
    andi t5, t5, 0x1F           # bits[11:7] (rd in formats that have rd)

    srli t6, t3, 15
    andi t6, t6, 0x1F           # bits[19:15] (rs1 in formats that have rs1)

    srli t0, t3, 12
    andi t0, t0, 0x07           # bits[14:12] (funct3 in formats that have it)

    # Print instruction number.
    la   a0, msg_number
    li   a7, 4
    ecall
    mv   a0, s2                 # RARS: integer argument
    li   a7, 1                  # RARS: print integer
    ecall
    la   a0, newline
    li   a7, 4
    ecall

    # Print opcode.
    la   a0, msg_opcode
    li   a7, 4
    ecall
    mv   a0, t4                 # RARS: integer argument
    li   a7, 1                  # RARS: print integer
    ecall
    la   a0, newline
    li   a7, 4
    ecall

    # Print raw [11:7] slice. It is not an rd field in S/B formats.
    la   a0, msg_rd
    li   a7, 4
    ecall
    mv   a0, t5                 # RARS: integer argument
    li   a7, 1                  # RARS: print integer
    ecall
    la   a0, newline
    li   a7, 4
    ecall

    # Print raw [19:15] slice. It is not an rs1 field in U/J formats.
    la   a0, msg_rs1
    li   a7, 4
    ecall
    mv   a0, t6                 # RARS: integer argument
    li   a7, 1                  # RARS: print integer
    ecall
    la   a0, newline
    li   a7, 4
    ecall

    # Print raw [14:12] slice. It is not funct3 in U/J formats.
    la   a0, msg_funct3
    li   a7, 4
    ecall
    mv   a0, t0                 # RARS: integer argument
    li   a7, 1                  # RARS: print integer
    ecall
    la   a0, newline
    li   a7, 4
    ecall

    # BONUS: identify and print each selected instruction mnemonic.
    la   a0, msg_mnemonic
    li   a7, 4
    ecall

    # R-type: add (opcode 0x33, funct3 0, funct7 0).
    li   t6, 0x33
    bne  t4, t6, check_i_type
    srli t6, t3, 25
    andi t6, t6, 0x7F
    bne  t6, zero, print_unknown
    bne  t0, zero, print_unknown
    la   a0, mn_add
    li   a7, 4
    ecall
    j    mnemonic_done

check_i_type:
    # I-type: addi (opcode 0x13, funct3 0).
    li   t6, 0x13
    bne  t4, t6, check_s_type
    bne  t0, zero, print_unknown
    la   a0, mn_addi
    li   a7, 4
    ecall
    j    mnemonic_done

check_s_type:
    # S-type: sw (opcode 0x23, funct3 2).
    li   t6, 0x23
    bne  t4, t6, check_b_type
    li   t6, 2
    bne  t0, t6, print_unknown
    la   a0, mn_sw
    li   a7, 4
    ecall
    j    mnemonic_done

check_b_type:
    # B-type: beq (opcode 0x63, funct3 0).
    li   t6, 0x63
    bne  t4, t6, check_u_type
    bne  t0, zero, print_unknown
    la   a0, mn_beq
    li   a7, 4
    ecall
    j    mnemonic_done

check_u_type:
    # U-type: LUI (opcode 0x37).
    li   t6, 0x37
    bne  t4, t6, check_j_type
    la   a0, mn_lui
    li   a7, 4
    ecall
    j    mnemonic_done

check_j_type:
    # J-type: JAL (opcode 0x6F).
    li   t6, 0x6F
    bne  t4, t6, print_unknown
    la   a0, mn_jal
    li   a7, 4
    ecall
    j    mnemonic_done

print_unknown:
    la   a0, mn_unknown
    li   a7, 4
    ecall

mnemonic_done:
    la   a0, newline
    li   a7, 4
    ecall

    addi s1, s1, -1
    addi s2, s2, 1
    j    decode_loop

decode_exit:
    li   a7, 10                 # RARS: exit
    ecall
