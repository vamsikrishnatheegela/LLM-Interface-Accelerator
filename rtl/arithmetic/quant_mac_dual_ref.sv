`timescale 1ns/1ps

module quant_mac_dual_ref #(
    parameter int ACC_WIDTH = 32
)(
    input logic clk_i,
    input logic rst_ni,
    input logic valid_i,
    input logic clear_i,
    input logic precision_i,

    input logic [7:0] operand_a_i,
    input logic [7:0] operand_b_i,

    output logic valid_o,
    output logic signed [ACC_WIDTH-1:0] accumulator_o
);

    logic signed [7:0] a_int8;
    logic signed [7:0] b_int8;

    logic signed [3:0] a_int4;
    logic signed [3:0] b_int4;

    logic signed [15:0] product_int8;
    logic signed [7:0] product_int4;

    logic signed [15:0] product_selected;
    logic signed [ACC_WIDTH-1:0] product_ext;

    initial begin
        if (ACC_WIDTH < 16)
            $error("ACC_WIDTH must be at least 16");
    end

    assign a_int8 = $signed(operand_a_i);
    assign b_int8 = $signed(operand_b_i);

    assign a_int4 = $signed(operand_a_i[3:0]);
    assign b_int4 = $signed(operand_b_i[3:0]);

    assign product_int8 = a_int8 * b_int8;
    assign product_int4 = a_int4 * b_int4;

    assign product_selected =
        precision_i
        ? {{8{product_int4[7]}}, product_int4}
        : product_int8;

    assign product_ext = {
        {(ACC_WIDTH-16){product_selected[15]}},
        product_selected
    };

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
