# ================================================================
# Part 2 - Option A: Recursive Merge Sort (RARS)
#
# Function interface:
#   merge_sort(a0 = address of array,
#              a1 = address of temporary array,
#              a2 = left index,
#              a3 = right index)
#
# The indexes are inclusive. For example, an array of 8 elements
# is sorted by calling merge_sort(array, temp, 0, 7).
#
# This program demonstrates three different test arrays.
# RARS system calls are used for printing strings, integers,
# characters, and exiting.
# ================================================================

.data
.align 2

# Test case 1: 10 integers, including negative values and duplicates
array1: .word 38, -4, 17, 0, 99, -21, 8, 8, 3, -7
temp1:  .space 40

# Test case 2: 5 integers in descending order
array2: .word 5, 4, 3, 2, 1
temp2:  .space 20

# Test case 3: 12 integers with a wider range of signed values
array3: .word -10, -30, 20, 0, 7, -1, 100, 42, -5, 6, 2, -15
temp3:  .space 48

msg1: .asciiz "Test 1 - sorted array: "
msg2: .asciiz "Test 2 - sorted array: "
msg3: .asciiz "Test 3 - sorted array: "
newline: .asciiz "\n"

.text
.globl main

main:
    # Keep the stack pointer 16-byte aligned before making calls.
    andi sp, sp, -16

    # Test case 1: sort array1[0..9]

    la a0, msg1
    li a7, 4
    ecall

    la a0, array1       # a0 = array address
    la a1, temp1        # a1 = temporary array address
    li a2, 0            # a2 = left index
    li a3, 9            # a3 = right index (10 elements: 0..9)
    call merge_sort

    la a0, array1
    li a1, 10            # number of elements to print
    call print_array

    # Test case 2: sort array2[0..4]

    la a0, msg2
    li a7, 4
    ecall

    la a0, array2
    la a1, temp2
    li a2, 0
    li a3, 4            # 5 elements: 0..4
    call merge_sort

    la a0, array2
    li a1, 5
    call print_array

    # Test case 3: sort array3[0..11]

    la a0, msg3
    li a7, 4
    ecall

    la a0, array3
    la a1, temp3
    li a2, 0
    li a3, 11           # 12 elements: 0..11
    call merge_sort

    la a0, array3
    li a1, 12
    call print_array

    # Exit the program
    li a7, 10
    ecall

# merge_sort
#
# Input:
#   a0 = array base address
#   a1 = temporary array base address
#   a2 = left index
#   a3 = right index
#
# It sorts the inclusive range array[left..right].
#
# Saved registers used:
#   s0 = array base address
#   s1 = temporary array base address
#   s2 = left index
#   s3 = right index
#   s4 = middle index
#
# A 32-byte frame keeps sp 16-byte aligned and saves ra and s0-s4.
# ================================================================
merge_sort:
    # Function prologue: make a stack frame and save registers.
    addi sp, sp, -32
    sw ra, 28(sp)
    sw s0, 24(sp)
    sw s1, 20(sp)
    sw s2, 16(sp)
    sw s3, 12(sp)
    sw s4, 8(sp)

    # Keep this call's inputs safe across recursive function calls.
    mv s0, a0
    mv s1, a1
    mv s2, a2
    mv s3, a3

    # Base case: zero or one element is already sorted.
    bge s2, s3, merge_sort_done

    # middle = (left + right) / 2
    add t0, s2, s3
    srli s4, t0, 1

    # First recursive call: sort the left half [left..middle].
    mv a0, s0
    mv a1, s1
    mv a2, s2
    mv a3, s4
    call merge_sort

    # Second recursive call: sort the right half [middle+1..right].
    mv a0, s0
    mv a1, s1
    addi a2, s4, 1
    mv a3, s3
    call merge_sort

    # Both halves are now sorted. Merge them into one sorted range.
    mv a0, s0             # array address
    mv a1, s1             # temporary array address
    mv a2, s2             # left
    mv a3, s4             # middle
    mv a4, s3             # right
    call merge_ranges

merge_sort_done:
    # Function epilogue: restore registers and return to caller.
    lw s4, 8(sp)
    lw s3, 12(sp)
    lw s2, 16(sp)
    lw s1, 20(sp)
    lw s0, 24(sp)
    lw ra, 28(sp)
    addi sp, sp, 32
    ret


# ================================================================
# merge_ranges
#
# Input:
#   a0 = array base address
#   a1 = temporary array base address
#   a2 = left index
#   a3 = middle index
#   a4 = right index
#
# Merges two already-sorted ranges:
#   array[left..middle]
#   array[middle+1..right]
#
# This is a leaf function (it does not call another function), so it
# uses only caller-saved temporary/argument registers and needs no
# stack frame of its own.
# ================================================================
merge_ranges:
    mv t0, a2             # i = left
    addi t1, a3, 1        # j = middle + 1
    mv t2, a2             # k = left (destination index in temp)

merge_compare_loop:
    # If the left half is exhausted, copy the remaining right half.
    bgt t0, a3, copy_right_remaining

    # If the right half is exhausted, copy the remaining left half.
    bgt t1, a4, copy_left_remaining

    # Load array[i] into a5.
    slli t6, t0, 2        # byte offset = i * 4
    add t6, a0, t6
    lw a5, 0(t6)

    # Load array[j] into a6.
    slli t6, t1, 2        # byte offset = j * 4
    add t6, a0, t6
    lw a6, 0(t6)

    # Signed comparison: choose the smaller value first.
    ble a5, a6, take_left_value

    # Right value is smaller: temp[k] = array[j].
take_right_value:
    slli t6, t2, 2
    add t6, a1, t6
    sw a6, 0(t6)
    addi t1, t1, 1        # j++
    addi t2, t2, 1        # k++
    j merge_compare_loop

    # Left value is smaller or equal: temp[k] = array[i].
take_left_value:
    slli t6, t2, 2
    add t6, a1, t6
    sw a5, 0(t6)
    addi t0, t0, 1        # i++
    addi t2, t2, 1        # k++
    j merge_compare_loop


# Copy any values left in the left half.
copy_left_remaining:
    bgt t0, a3, copy_back_setup

    slli t6, t0, 2
    add t6, a0, t6
    lw a5, 0(t6)

    slli t6, t2, 2
    add t6, a1, t6
    sw a5, 0(t6)

    addi t0, t0, 1
    addi t2, t2, 1
    j copy_left_remaining


# Copy any values left in the right half.
copy_right_remaining:
    bgt t1, a4, copy_back_setup

    slli t6, t1, 2
    add t6, a0, t6
    lw a5, 0(t6)

    slli t6, t2, 2
    add t6, a1, t6
    sw a5, 0(t6)

    addi t1, t1, 1
    addi t2, t2, 1
    j copy_right_remaining


# Copy the merged range from temp[left..right] back into array.
copy_back_setup:
    mv t0, a2             # i = left

copy_back_loop:
    bgt t0, a4, merge_done

    # Read temp[i].
    slli t6, t0, 2
    add t6, a1, t6
    lw a5, 0(t6)

    # Write the value back to array[i].
    slli t6, t0, 2
    add t6, a0, t6
    sw a5, 0(t6)

    addi t0, t0, 1
    j copy_back_loop

merge_done:
    ret


# ================================================================
# print_array
#
# Input:
#   a0 = array base address
#   a1 = number of elements
#
# Prints all elements on one line. Uses RARS ECALL services:
#   a7 = 1  -> print integer in a0
#   a7 = 11 -> print character in a0
# ================================================================
print_array:
    mv t0, a0             # current element address
    li t1, 0              # index = 0
    mv t2, a1             # number of elements

print_array_loop:
    bge t1, t2, print_array_done

    lw a0, 0(t0)          # load current integer
    li a7, 1              # RARS: PrintInt
    ecall

    li a0, 32             # ASCII space
    li a7, 11             # RARS: PrintChar
    ecall

    addi t0, t0, 4        # move to next word
    addi t1, t1, 1        # index++
    j print_array_loop

print_array_done:
    li a0, 10             # ASCII newline
    li a7, 11             # RARS: PrintChar
    ecall
    ret
