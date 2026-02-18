# RV64I Minimal Assembler (BIG-ENDIAN)
# Supports: addi, add, sub, and, or, ld, sd, beq
# ALSO updates seq_tb.v instr_desc[] automatically

import re

# Opcodes
OP_R      = 0b0110011
OP_I      = 0b0010011
OP_LOAD   = 0b0000011
OP_STORE  = 0b0100011
OP_BRANCH = 0b1100011


# -----------------------------
# Utility
# -----------------------------

def reg_num(reg):
    return int(reg.replace("x", ""))

def sign_extend(value, bits):
    return value & ((1 << bits) - 1)

def encode_r(funct7, rs2, rs1, funct3, rd, opcode):
    return (
        (funct7 << 25) |
        (rs2 << 20) |
        (rs1 << 15) |
        (funct3 << 12) |
        (rd << 7) |
        opcode
    )

def encode_i(imm, rs1, funct3, rd, opcode):
    imm = sign_extend(imm, 12)
    return (
        (imm << 20) |
        (rs1 << 15) |
        (funct3 << 12) |
        (rd << 7) |
        opcode
    )

def encode_s(imm, rs2, rs1, funct3, opcode):
    imm = sign_extend(imm, 12)
    imm_11_5 = (imm >> 5) & 0x7F
    imm_4_0  = imm & 0x1F
    return (
        (imm_11_5 << 25) |
        (rs2 << 20) |
        (rs1 << 15) |
        (funct3 << 12) |
        (imm_4_0 << 7) |
        opcode
    )

def encode_b(imm, rs2, rs1, funct3, opcode):
    imm = sign_extend(imm, 13)
    imm_12   = (imm >> 12) & 0x1
    imm_10_5 = (imm >> 5) & 0x3F
    imm_4_1  = (imm >> 1) & 0xF
    imm_11   = (imm >> 11) & 0x1

    return (
        (imm_12 << 31) |
        (imm_10_5 << 25) |
        (rs2 << 20) |
        (rs1 << 15) |
        (funct3 << 12) |
        (imm_4_1 << 8) |
        (imm_11 << 7) |
        opcode
    )


# -----------------------------
# Assembler
# -----------------------------

def assemble_line(line):
    parts = re.split(r'[,\s()]+', line.strip())
    parts = [p for p in parts if p]
    inst = parts[0]

    if inst == "add":
        rd, rs1, rs2 = map(reg_num, parts[1:4])
        return encode_r(0b0000000, rs2, rs1, 0b000, rd, OP_R)

    elif inst == "sub":
        rd, rs1, rs2 = map(reg_num, parts[1:4])
        return encode_r(0b0100000, rs2, rs1, 0b000, rd, OP_R)

    elif inst == "and":
        rd, rs1, rs2 = map(reg_num, parts[1:4])
        return encode_r(0b0000000, rs2, rs1, 0b111, rd, OP_R)

    elif inst == "or":
        rd, rs1, rs2 = map(reg_num, parts[1:4])
        return encode_r(0b0000000, rs2, rs1, 0b110, rd, OP_R)

    elif inst == "addi":
        rd = reg_num(parts[1])
        rs1 = reg_num(parts[2])
        imm = int(parts[3])
        return encode_i(imm, rs1, 0b000, rd, OP_I)

    elif inst == "ld":
        rd = reg_num(parts[1])
        imm = int(parts[2])
        rs1 = reg_num(parts[3])
        return encode_i(imm, rs1, 0b011, rd, OP_LOAD)

    elif inst == "sd":
        rs2 = reg_num(parts[1])
        imm = int(parts[2])
        rs1 = reg_num(parts[3])
        return encode_s(imm, rs2, rs1, 0b011, OP_STORE)

    elif inst == "beq":
        rs1 = reg_num(parts[1])
        rs2 = reg_num(parts[2])
        imm = int(parts[3])
        return encode_b(imm, rs2, rs1, 0b000, OP_BRANCH)

    else:
        raise ValueError(f"Unsupported instruction: {inst}")


# -----------------------------
# MAIN FLOW
# -----------------------------

assembly_lines = []
machine_codes = []

# Step 1: Read instructions_exp.txt
with open("instructions_exp.txt", "r") as f:
    for line in f:
        stripped = line.strip()

        if not stripped:
            continue

        if stripped.startswith("#"):
            continue

        # Save full line (with inline comments)
        assembly_lines.append(stripped)

        # Remove inline comments for encoding
        clean_line = stripped.split("#")[0].strip()
        machine_codes.append(assemble_line(clean_line))


# Step 2: Write BIG-ENDIAN instructions.txt
with open("instructions.txt", "w") as f:
    for code in machine_codes:
        for i in reversed(range(4)):  # BIG-ENDIAN
            byte = (code >> (8 * i)) & 0xFF
            f.write(f"{byte:02x}\n")

print("instructions.txt generated (BIG-ENDIAN).")


# Step 3: Update seq_tb.v automatically
with open("seq_tb.v", "r") as f:
    tb_lines = f.readlines()

new_tb_lines = []
instr_index = 0

for line in tb_lines:

    if re.match(r'\s*instr_desc\[\d+\]\s*=', line):

        if instr_index < len(assembly_lines):
            new_line = f'        instr_desc[{instr_index}] = "{assembly_lines[instr_index]}";\n'
        else:
            new_line = f'        instr_desc[{instr_index}] = "INVALID";\n'

        new_tb_lines.append(new_line)
        instr_index += 1

    else:
        new_tb_lines.append(line)

with open("seq_tb.v", "w") as f:
    f.writelines(new_tb_lines)

print("seq_tb.v updated automatically with instruction descriptions.")
print("All tasks completed successfully.")
