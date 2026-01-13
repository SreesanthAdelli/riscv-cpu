`include "cpu.sv"

module top (
    input  logic clk,
    output logic LED,       // Active low
    output logic RGB_R,
    output logic RGB_G,
    output logic RGB_B
);
    // Reset switch tied to off
    logic new_SW;
    assign new_SW = 1'b0;

    // Instantiate CPU
    logic       led;
    logic       red, green, blue;

    cpu my_cpu (
        .clk(clk),
        .SW_RESET(new_SW),
        .led(led),
        .red(red),
        .green(green),
        .blue(blue)
    );

    assign LED = ~led;
    assign RGB_R = ~red;
    assign RGB_G = ~green;
    assign RGB_B = ~blue;
    

endmodule
