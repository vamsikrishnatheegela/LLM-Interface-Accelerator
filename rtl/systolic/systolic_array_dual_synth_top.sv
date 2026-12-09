`timescale 1ns/1ps

module systolic_array_dual_synth_top #(
    parameter int N = 2,
    parameter int ACC_WIDTH = 32
)(
    input logic clk_i,
    input logic rst_ni,
    input logic clear_i,
    input logic valid_i,
    input logic precision_i,

    input logic [N*8-1:0] a_rows_i,
    input logic [N*8-1:0] b_cols_i,

    output logic [N*N*ACC_WIDTH-1:0] accumulators_o,
    output logic [N*N-1:0] valid_o
);

    systolic_array_dual #(
        .N(N),
        .ACC_WIDTH(ACC_WIDTH)
    ) u_systolic_array (
        .clk_i(clk_i),
        .rst_ni(rst_ni),
        .clear_i(clear_i),
        .valid_i(valid_i),
        .precision_i(precision_i),
        .a_rows_i(a_rows_i),
        .b_cols_i(b_cols_i),
        .accumulators_o(accumulators_o),
        .valid_o(valid_o)
    );

endmodule
