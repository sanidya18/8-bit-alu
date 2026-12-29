# 8-bit ALU

An 8-bit arithmetic logic unit in Verilog. A 4-bit opcode selects one of seven functional blocks, and a 16-to-1 mux puts that block's output on a shared 16-bit result bus. This repo contains the design (RTL) only.

![ALU](docs/alu_top.png)

## Opcodes

| Opcode | Operation | Block | `Result` |
|---|---|---|---|
| 0 | No operation | - | 0 |
| 1 | Add | Arithmetic | A + B |
| 2 | Subtract | Arithmetic | A - B |
| 3 | Multiply | Arithmetic | A x B, unsigned |
| 4 | Add 2's complement of B | Arithmetic | A + (~B + 1) |
| 5 | AND | Logical | A & B |
| 6 | OR | Logical | A \| B |
| 7 | NOT | Logical | ~A |
| 8 | NAND | Logical | ~(A & B) |
| 9 | NOR | Logical | ~(A \| B) |
| 10 | Secure check | Secure | 0. The answer is on `status_flag` |
| 11 | Configure | Configuration | DIP switch bits, reordered |
| 12 | Compare | Comparator | `80` if A > B, `01` if A < B, `00` if equal (hex) |
| 13 | Code conversion | Code conversion | Converted value |
| 14 | Read flags | Result block | Completion flags |
| 15 | No operation | - | 0 |

A is `accumulator` and B is `auxiliary_b_register`.

## Ports

| Signal | Direction | Width | Description |
|---|---|---|---|
| `accumulator` | input | 8 | Operand A |
| `auxiliary_b_register` | input | 8 | Operand B |
| `opcode` | input | 4 | Operation select |
| `dip_switches` | input | 8 | Input for the configuration, code conversion and secure blocks |
| `configuration_code` | input | 3 | Bit order for the configuration block |
| `key` | input | 8 | Key for the secure block |
| `init` | input | 1 | Active-low enable for the decoder |
| `Result` | output | 16 | Output of the selected block |
| `carry` | output | 1 | Carry from addition |
| `zero_flag` | output | 1 | A equals B (see known issues) |
| `status_flag` | output | 1 | Key matches |
| `cc_done_flag` | output | 1 | Code conversion has run |

The top module is `top_module` in `rtl/top_module.v`.

## Blocks

### Opcode decoder

A 4-to-16 decoder. Exactly one block is enabled at a time.

![Opcode decoder](docs/opcode_decoder.png)

### Arithmetic block

![Arithmetic block](docs/arithmetic_block.png)

### Logical block

![Logical block](docs/logical_block.png)

### Comparator block

![Comparator block](docs/comparator_block.png)

### Code conversion block

Converts `dip_switches[3:0]`. The type is set by `dip_switches[7:4]`: 1 = BCD, 2 = Gray, 3 = Excess-3, 4 = Excess-5.

![Code conversion block](docs/code_conversion_block.png)

### Configuration block

Reorders the DIP switch bits. Each digit is the input bit used, from MSB to LSB.

| `configuration_code` | Bit order |
|---|---|
| 1 | 2 2 0 1 4 4 0 3 |
| 2 | 2 3 4 7 5 1 6 0 |
| 3 | 7 5 4 2 3 1 2 0 |
| 4 | 1 1 2 2 4 4 6 6 |
| 5 | 4 0 5 0 6 0 7 0 |
| Others | 7 6 5 4 3 2 1 0 (unchanged) |

![Configuration block](docs/configuration_block.png)

### Secure block

Sets `status_flag` when `key` matches the input.

![Secure block](docs/secure_block.png)

### Result block

Collects the completion flags into one 16-bit word.

![Result block](docs/result_block.png)

### Result mux

![Result mux](docs/result_mux.png)

## Known issues

- `zero_flag` never goes high, even when A equals B.
- Most completion flags are lost once the opcode changes, so opcode 14 only reports the secure and code conversion flags.
- `carry` is not updated by subtraction, and can keep its value from an earlier addition.
- The configured value does not reach the code conversion and secure blocks. They always use the DIP switches.

## Author

Sanidya Benarjee Yajjala
