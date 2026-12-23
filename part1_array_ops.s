# ============================================================
# MEDS Module 3 - Grand Assignment, Part 1
# Array processing + selection-sort bonus
# Target simulator: RARS
# RARS ECALL convention: a7 = service number, a0 = argument
# ============================================================

.data
.align 2
numbers:       .word 7, -3, 15, -8, 0, 22, -1, 5, -12, 9, 4, -6
array_size:    .word 12

msg_sum:       .asciz "Sum: "
msg_min:       .asciz "Minimum: "
msg_max:       .asciz "Maximum: "
msg_negative:  .asciz "Negative count: "
msg_sorted:    .asciz "Sorted array: "
comma_space:   .asciz ", "
newline:       .asciz "\n"

.text
.globl main

main:
    # sum_array(numbers, 12)
    la   a0, msg_sum
    li   a7, 4
    ecall
    la   a0, numbers
    li   a1, 12
    call sum_array
    li   a7, 1                  # RARS: print integer in a0
    ecall
    la   a0, newline
    li   a7, 4
    ecall

    # find_min(numbers, 12)
    la   a0, msg_min
    li   a7, 4
    ecall
    la   a0, numbers
    li   a1, 12
    call find_min
    li   a7, 1                  # RARS: print integer in a0
    ecall
    la   a0, newline
    li   a7, 4
    ecall

    # find_max(numbers, 12)
    la   a0, msg_max
    li   a7, 4
    ecall
    la   a0, numbers
    li   a1, 12
    call find_max
    li   a7, 1                  # RARS: print integer in a0
    ecall
    la   a0, newline
    li   a7, 4
    ecall

    # count_negative(numbers, 12)
    la   a0, msg_negative
    li   a7, 4
    ecall
    la   a0, numbers
    li   a1, 12
    call count_negative
    li   a7, 1                  # RARS: print integer in a0
    ecall
    la   a0, newline
    li   a7, 4
    ecall

    # BONUS: sort the original array in-place using selection sort.
    la   a0, numbers
    li   a1, 12
    call selection_sort
    la   a0, msg_sorted
    li   a7, 4
    ecall
    la   a0, numbers
    li   a1, 12
    call print_array

    # Exit RARS program.
    li   a7, 10                 # RARS: exit
    ecall

# sum_array(a0 = array_ptr, a1 = size) -> a0 = signed sum
# Leaf function: uses only caller-saved temporary registers.

sum_array:
    li   t0, 0                  # running sum
    bge  zero, a1, sum_done     # size <= 0 -> return 0

sum_loop:
    lw   t1, 0(a0)              # read current signed word
    add  t0, t0, t1
    addi a0, a0, 4              # next 32-bit element
    addi a1, a1, -1
    bne  a1, zero, sum_loop

sum_done:
    mv   a0, t0
    ret

# find_min(a0 = array_ptr, a1 = size) -> a0 = signed minimum
# Assumes a non-empty array for the assignment; returns 0 for
# an empty/non-positive size to avoid reading outside the array.

find_min:
    bge  zero, a1, min_empty
    lw   t0, 0(a0)              # first value is initial minimum
    addi a0, a0, 4
    addi a1, a1, -1
    beq  a1, zero, min_done

min_loop:
    lw   t1, 0(a0)
    blt  t1, t0, min_update     # signed comparison
    j    min_next

min_update:
    mv   t0, t1

min_next:
    addi a0, a0, 4
    addi a1, a1, -1
    bne  a1, zero, min_loop

min_done:
    mv   a0, t0
    ret

min_empty:
    li   a0, 0
    ret

# find_max(a0 = array_ptr, a1 = size) -> a0 = signed maximum

find_max:
    bge  zero, a1, max_empty
    lw   t0, 0(a0)              # first value is initial maximum
    addi a0, a0, 4
    addi a1, a1, -1
    beq  a1, zero, max_done

max_loop:
    lw   t1, 0(a0)
    blt  t0, t1, max_update     # signed comparison
    j    max_next

max_update:
    mv   t0, t1

max_next:
    addi a0, a0, 4
    addi a1, a1, -1
    bne  a1, zero, max_loop

max_done:
    mv   a0, t0
    ret

max_empty:
    li   a0, 0
    ret

# count_negative(a0 = array_ptr, a1 = size) -> a0 = count
# Uses BLT (signed) so values with the sign bit set are negative.

count_negative:
    li   t0, 0
    bge  zero, a1, count_done

count_loop:
    lw   t1, 0(a0)
    bge  t1, zero, count_next  # skip zero and positive numbers
    addi t0, t0, 1

count_next:
    addi a0, a0, 4
    addi a1, a1, -1
    bne  a1, zero, count_loop

count_done:
    mv   a0, t0
    ret

# BONUS: selection_sort(a0 = array_ptr, a1 = size)
# Sorts the array in-place in ascending signed order.
# Leaf function; uses only t0-t6, so no callee-saved registers
# need to be saved.

selection_sort:
    li   t0, 0                  # i = 0

sort_outer:
    addi t6, a1, -1             # last useful outer index = size - 1
    bge  t0, t6, sort_done      # stop when i >= size - 1
    mv   t1, t0                 # min_index = i
    addi t2, t0, 1              # j = i + 1

sort_inner:
    bge  t2, a1, sort_swap      # inner scan finished

    # Load array[j] into t4.
    slli t5, t2, 2
    add  t5, a0, t5
    lw   t4, 0(t5)

    # Load array[min_index] into t3.
    slli t5, t1, 2
    add  t5, a0, t5
    lw   t3, 0(t5)

    blt  t4, t3, sort_new_min  # signed comparison
    j    sort_next

sort_new_min:
    mv   t1, t2

sort_next:
    addi t2, t2, 1
    j    sort_inner

sort_swap:
    beq  t1, t0, sort_outer_next

    # t5 = &array[i], t6 = &array[min_index]
    slli t5, t0, 2
    add  t5, a0, t5
    lw   t3, 0(t5)              # old array[i]

    slli t6, t1, 2
    add  t6, a0, t6
    lw   t4, 0(t6)              # old array[min_index]

    sw   t4, 0(t5)
    sw   t3, 0(t6)

sort_outer_next:
    addi t0, t0, 1
    j    sort_outer

sort_done:
    ret

# print_array(a0 = array_ptr, a1 = size)
# RARS console output helper. Leaf function.

print_array:
    mv   t0, a0                 # current address
    mv   t1, a1                 # remaining element count
    li   t2, 0                  # number already printed

print_array_loop:
    bge  t2, t1, print_array_done
    lw   t3, 0(t0)

    mv   a0, t3                 # RARS: integer argument in a0
    li   a7, 1                  # RARS: print integer
    ecall

    addi t2, t2, 1
    addi t0, t0, 4
    bge  t2, t1, print_array_done
    la   a0, comma_space
    li   a7, 4
    ecall
    j    print_array_loop

print_array_done:
    la   a0, newline
    li   a7, 4
    ecall
    ret
