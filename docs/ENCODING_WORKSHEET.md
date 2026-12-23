# Instruction Encoding Worksheet

All words below are 32-bit RV32I encodings. Register numbers are written in five-bit binary.
For B-type and J-type instructions, the encoded immediate is a **byte offset** and its low
bit is implicit zero. The split immediate fields are placed in the special bit positions
required by the format.

## 1. R-type — `add x5, x6, x7`

| Field | Value | Bits |
|---|---:|---|
| `funct7` | 0 | `0000000` |
| `rs2` | x7 = 7 | `00111` |
| `rs1` | x6 = 6 | `00110` |
| `funct3` | 0 | `000` |
| `rd` | x5 = 5 | `00101` |
| `opcode` | `0x33` | `0110011` |

```text
0000000 00111 00110 000 00101 0110011
Hex = 0x007302B3
```

## 2. I-type — `addi x8, x9, -12`

The 12-bit two's-complement representation of `-12` is `0xFF4`.

| Field | Value | Bits |
|---|---:|---|
| `imm[11:0]` | -12 | `111111110100` |
| `rs1` | x9 = 9 | `01001` |
| `funct3` | 0 | `000` |
| `rd` | x8 = 8 | `01000` |
| `opcode` | `0x13` | `0010011` |

```text
111111110100 01001 000 01000 0010011
Hex = 0xFF448413
```

## 3. S-type — `sw x10, 20(x11)`

The 12-bit store offset is `20 = 0x014 = 000000010100`.

| Field | Value | Bits |
|---|---:|---|
| `imm[11:5]` | upper offset bits | `0000000` |
| `rs2` | x10 = 10 | `01010` |
| `rs1` | x11 = 11 | `01011` |
| `funct3` | 2 (word store) | `010` |
| `imm[4:0]` | lower offset bits | `10100` |
| `opcode` | `0x23` | `0100011` |

```text
0000000 01010 01011 010 10100 0100011
Hex = 0x00A5AA23
```

## 4. B-type — `beq x12, x13, +16`

The branch target is 16 bytes ahead of the branch instruction. B-type immediates encode
`imm[12]`, `imm[10:5]`, `imm[4:1]`, and `imm[11]` in a rearranged order; bit 0 is implicit
zero. For `+16`, `imm[4:1] = 1000` and all other encoded immediate bits are zero.

| Field | Value | Bits |
|---|---:|---|
| `imm[12]` | 0 | `0` |
| `imm[10:5]` | 0 | `000000` |
| `rs2` | x13 = 13 | `01101` |
| `rs1` | x12 = 12 | `01100` |
| `funct3` | 0 (`beq`) | `000` |
| `imm[4:1]` | 8 | `1000` |
| `imm[11]` | 0 | `0` |
| `opcode` | `0x63` | `1100011` |

```text
0 000000 01101 01100 000 1000 0 1100011
Hex = 0x00D60863
```

## 5. U-type — `lui x14, 0x12345`

The 20-bit upper immediate is placed directly in instruction bits `[31:12]`.

| Field | Value | Bits |
|---|---:|---|
| `imm[31:12]` | `0x12345` | `00010010001101000101` |
| `rd` | x14 = 14 | `01110` |
| `opcode` | `0x37` | `0110111` |

```text
00010010001101000101 01110 0110111
Hex = 0x12345737
```

## 6. J-type — `jal x1, +32`

The jump target is 32 bytes ahead. J-type stores `imm[20]`, `imm[10:1]`, `imm[11]`,
and `imm[19:12]` in a rearranged order; bit 0 is implicit zero. For `+32`,
`imm[10:1] = 0000010000` and the other encoded immediate bits are zero.

| Field | Value | Bits |
|---|---:|---|
| `imm[20]` | 0 | `0` |
| `imm[10:1]` | 16 | `0000010000` |
| `imm[11]` | 0 | `0` |
| `imm[19:12]` | 0 | `00000000` |
| `rd` | x1 = 1 | `00001` |
| `opcode` | `0x6F` | `1101111` |

```text
0 0000010000 0 00000000 00001 1101111
Hex = 0x020000EF
```

## Decoder field values

The assembly program extracts the same fixed bit positions for every word. The values are
printed in decimal.

| Format / instruction | Hex word | opcode `[6:0]` | bits `[11:7]` | bits `[19:15]` | bits `[14:12]` |
|---|---:|---:|---:|---:|---:|
| R — `add x5,x6,x7` | `0x007302B3` | 51 | 5 | 6 | 0 |
| I — `addi x8,x9,-12` | `0xFF448413` | 19 | 8 | 9 | 0 |
| S — `sw x10,20(x11)` | `0x00A5AA23` | 35 | 20 | 11 | 2 |
| B — `beq x12,x13,+16` | `0x00D60863` | 99 | 16 | 12 | 0 |
| U — `lui x14,0x12345` | `0x12345737` | 55 | 14 | 8 | 5 |
| J — `jal x1,+32` | `0x020000EF` | 111 | 1 | 0 | 0 |

**Important:** In S- and B-type instructions, bits `[11:7]` are immediate bits, not an `rd`
register. In U- and J-type instructions, bits `[19:15]` and `[14:12]` are part of the
immediate, not `rs1` and `funct3`. The decoder prints the requested bit slices literally;
the instruction format determines what each slice means.
