`timescale 1ns/1ps

module quant_mac_int8_ref #(
    parameter int ACC_WIDTH = 32
)(
    input  logic clk_i,
    input  logic rst_ni,

    input  logic valid_i,
    input  logic clear_i,

    input  logic signed [7:0] operand_a_i,
    input  logic signed [7:0] operand_b_i,

    output logic valid_o,
    output logic signed [ACC_WIDTH-1:0] accumulator_o
);

    logic signed [15:0] product_s;
    logic signed [ACC_WIDTH-1:0] product_ext;

    assign product_s = operand_a_i * operand_b_i;

    assign product_ext = {
        {(ACC_WIDTH-16){product_s[15]}},
        product_s
    };

    initial begin
        if (ACC_WIDTH < 16)
            $error("ACC_WIDTH must be at least 16");
    end

    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            accumulator_o <= '0;
            valid_o <= 1'b0;
        end else begin
            valid_o <= 1'b0;

            if (clear_i)
                accumulator_o <= '0;

            if (valid_i) begin
                accumulator_o <= accumulator_o + product_ext;
                valid_o <= 1'b1;
            end
        end
    end

endmodule

