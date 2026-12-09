`timescale 1ns/1ps

module processing_element #(
    parameter int ACC_WIDTH = 32
)(
    // Clock and reset
    input  logic clk_i,
    input  logic rst_ni,

    // Control signals
    input  logic clear_i,
    input  logic valid_i,
    input  logic precision_i,

    // Input operands
    input  logic [7:0] a_i,
    input  logic [7:0] b_i,

    // Forwarded operands
    output logic [7:0] a_o,
    output logic [7:0] b_o,

    // Forwarded valid signal
    output logic valid_o,

    // Accumulator output
    output logic signed [ACC_WIDTH-1:0] accumulator_o
);

    // Internal signal for MAC valid output
    logic mac_valid_unused;


    // ------------------------------------------------
    // Operand forwarding pipeline
    // ------------------------------------------------

    always_ff @(posedge clk_i or negedge rst_ni) begin

        if (!rst_ni) begin

            a_o     <= '0;
            b_o     <= '0;
            valid_o <= 1'b0;

        end

        else begin

            // Forward operands to neighbouring PE
            a_o <= a_i;
            b_o <= b_i;

            // Pipeline valid signal
            valid_o <= valid_i;

        end

    end


    // ------------------------------------------------
    // MAC Unit
    // ------------------------------------------------

    quant_mac #(
        .ACC_WIDTH(ACC_WIDTH)
    ) u_quant_mac (

        .clk_i          (clk_i),
        .rst_ni         (rst_ni),

        .valid_i        (valid_i),
        .clear_i        (clear_i),
        .precision_i    (precision_i),

        .operand_a_i    (a_i),
        .operand_b_i    (b_i),

        .valid_o        (mac_valid_unused),
        .accumulator_o  (accumulator_o)

    );

endmodule
