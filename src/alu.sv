// This file contains the ALU module for the CPU. It performs arithmetic and logical operations based on the control signals provided.
// It takes the following inputs:
// - Two 32-bit operands (operand_a and operand_b)
// - A 4-bit control signal (alu_control) that determines the operation to be performed
// The ALU produces a 32-bit result (alu_result)
// Currently supported operations:
// - Addition

typedef enum logic [3:0] {
    ALU_ADD  = 4'b0000,
    ALU_SUB  = 4'b0001,
    ALU_AND  = 4'b0010,
    ALU_OR   = 4'b0011,
    ALU_XOR  = 4'b0100,
    ALU_SLL  = 4'b0101,
    ALU_SRL  = 4'b0110,
    ALU_SRA  = 4'b0111,
    ALU_SLT  = 4'b1000,
    ALU_SLTU = 4'b1001
} alu_op_t;


module ALU (
    input logic [31:0]  operand_a,
    input logic [31:0]  operand_b,
    input logic [3:0]   alu_control, // Control signal to select the operation. 4 bits. 
    output logic [31:0] alu_result
    );

    always_comb begin
        case (alu_control)
            ALU_ADD: alu_result = operand_a + operand_b; // Addition
            ALU_SUB: alu_result = operand_a - operand_b; // Subtraction
            ALU_AND: alu_result = operand_a & operand_b; // Bitwise AND
            ALU_OR:  alu_result = operand_a | operand_b; // Bitwise OR
            ALU_XOR: alu_result = operand_a ^ operand_b; // Bitwise XOR
            ALU_SLL: alu_result = operand_a << operand_b[4:0]; // Logical left shift
            ALU_SRL: alu_result = operand_a >> operand_b[4:0]; // Logical right shift
            ALU_SRA: alu_result = $signed(operand_a) >>> operand_b[4:0]; // Arithmetic right shift
            ALU_SLT: alu_result = ($signed(operand_a) < $signed(operand_b)) ? 32'b1 : 32'b0; // Set on less than (signed)
            ALU_SLTU: alu_result = (operand_a < operand_b) ? 32'b1 : 32'b0; // Set on less than (unsigned)
            default: alu_result = 32'b0; // Default case
        endcase
    end

endmodule
