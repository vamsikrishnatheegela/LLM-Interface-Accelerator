`timescale 1ns/1ps

module processing_element_dual #(
    parameter int ACC_WIDTH = 32
)(
    input logic clk_i,
    input logic rst_ni,

    input logic clear_i,
    input logic valid_i,
    input logic precision_i,

    input logic [7:0] a_i,
    input logic [7:0] b_i,

    output logic [7:0] a_o,
    output logic [7:0] b_o,

    output logic valid_o,

    output logic signed [ACC_WIDTH-1:0] accumulator_o
);

    // Activation and weight forwarding
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            a_o <= '0;
            b_o <= '0;
        end
        else begin
            a_o <= a_i;
            b_o <= b_i;
        end
    end

    // Dual-precision MAC
    quant_mac_dual_ref #(
        .ACC_WIDTH(ACC_WIDTH)
    ) u_quant_mac (
        .clk_i(clk_i),
        .rst_ni(rst_ni),

        .valid_i(valid_i),
        .clear_i(clear_i),
        .precision_i(precision_i),

        .operand_a_i(a_i),
        .operand_b_i(b_i),

        .valid_o(valid_o),
        .accumulator_o(accumulator_o)
    );

endmodule
