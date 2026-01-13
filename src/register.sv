// This file contains the register module for the CPU. It defines a set of 32 registers, each 32 bits wide.
// The first register (x0) is hardwired to zero. We can read from up to two registers simultaneously and write to one register.
module register (
    input logic         clk,
    input logic         write_enable,
    input logic [31:0]  write_data,
    input logic [4:0]   write_address,
    input logic [4:0]   read_address1,
    input logic [4:0]   read_address2,
    output logic [31:0] read_data1_output,
    output logic [31:0] read_data2_output
);

    // Defining 32 registers, each 32 bits wide
    logic [31:0] registers [31:0];
    
    initial begin
        // Initialize all registers to zero
        integer i;
        for (i = 0; i < 32; i = i + 1) begin
            registers[i] = 32'b0;
        end
    end

    // Write Port
    always_ff @(posedge clk) begin
        if (write_enable && (write_address != 5'b0)) begin
            registers[write_address] <= write_data;
        end
    end

    // Read ports
    assign read_data1_output = registers[read_address1];
    assign read_data2_output = registers[read_address2];
    
endmodule