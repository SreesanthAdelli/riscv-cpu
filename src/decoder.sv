// Decoder module for abstraction. This module decodes the instruction (32 bits) into a struct of fields.
// Immediates are extracted based on the opcode type. They are sign-extended where applicable. Aligned to the LSB, unused bits
// are filled with zeros. 32-bit immediates are used for simplicity, even if not all bits are needed.

typedef struct packed {
    logic [6:0]  opcode;
    logic [2:0]  funct3;
    logic [4:0]  rd;
    logic [4:0]  rs1;
    logic [4:0]  rs2;
    logic [6:0]  funct7;
    logic [31:0] imm;
} decoded_t;


module decoder (
    input logic [31:0] instruction,
    output decoded_t decoded
);
    always_comb begin
        // Extract fields from instruction
        decoded.opcode = instruction[6:0];
        decoded.rd     = instruction[11:7];
        decoded.funct3 = instruction[14:12];
        decoded.rs1    = instruction[19:15];
        decoded.rs2    = instruction[24:20];
        decoded.funct7 = instruction[31:25];
    end

    // Immediate extraction based on opcode type

    always_comb begin
        case (decoded.opcode)
            7'b0110111: // LUI
                decoded.imm = {instruction[31:12], 12'b0}; // U-immediate
            7'b0010111: // AUIPIC
                decoded.imm = {instruction[31:12], 12'b0}; // U-immediate
            7'b1101111: // JAL
                decoded.imm = {{11{instruction[31]}}, instruction[31], instruction[19:12], instruction[20], instruction[30:21], 1'b0}; // J-immediate. Sign extended from 20 bits to 32 bits.
            7'b1100111: // JALR
                decoded.imm = {{20{instruction[31]}}, instruction[31:20]}; // I-immediate. Sign extended from 12 bits to 32 bits.
            7'b1100011: // Branch instructions (BEQ, BNE, BLT, BGE, BLTU, BGEU)
                decoded.imm = {{19{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8], 1'b0}; // B-immediate. Sign extended from 13 bits to 32 bits.
            7'b0000011: // Load instructions (LB, LH, LW, LBU, LHU)
                decoded.imm = {{20{instruction[31]}}, instruction[31:20]}; // I-immediate. Sign extended from 12 bits to 32 bits.
            7'b0100011: // Store instructions (SB, SH, SW)
                decoded.imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]}; // S-immediate. Sign extended from 12 bits to 32 bits.
            7'b0010011: // I-type ALU instructions (ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI)
                decoded.imm = {{20{instruction[31]}}, instruction[31:20]}; // I-immediate. Sign extended from 12 bits to 32 bits.
            7'b0110011: // R-type ALU instructions (ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND)
                decoded.imm = 32'b0; // No immediate
            default:
                decoded.imm = 32'b0; // Default case
        endcase
    end
             

endmodule