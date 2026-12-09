`timescale 1ns/1ps

module systolic_array_2x2 #(
    parameter int ACC_WIDTH = 32
)(
    input logic clk_i,
    input logic rst_ni,

    input logic clear_i,
    input logic valid_i,
    input logic precision_i,

    // Two input rows of matrix A
    input logic [7:0] a_row0_i,
    input logic [7:0] a_row1_i,

    // Two input columns of matrix B
    input logic [7:0] b_col0_i,
    input logic [7:0] b_col1_i,

    // Four matrix output elements
    output logic signed [ACC_WIDTH-1:0] c00_o,
    output logic signed [ACC_WIDTH-1:0] c01_o,
    output logic signed [ACC_WIDTH-1:0] c10_o,
    output logic signed [ACC_WIDTH-1:0] c11_o,

    // Result-update valid signals
    output logic valid00_o,
    output logic valid01_o,
    output logic valid10_o,
    output logic valid11_o
);

    // ------------------------------------------------
    // Internal operand connections
    // ------------------------------------------------

    logic [7:0] a00_to_01;
    logic [7:0] b00_to_10;

    logic [7:0] a10_to_11;
    logic [7:0] b01_to_11;

    // Unused forwarded outputs
    logic [7:0] a01_unused;
    logic [7:0] b10_unused;

    logic [7:0] a11_unused;
    logic [7:0] b11_unused;

    // Internal skew registers
    logic [7:0] a_row1_skew;
    logic [7:0] b_col1_skew;

    // Internal valid connections
    logic valid00;
    logic valid01;
    logic valid10;
    logic valid11;


    // ------------------------------------------------
    // Input skewing
    //
    // Row 1 of A is delayed by one cycle.
    // Column 1 of B is delayed by one cycle.
    // ------------------------------------------------

    always_ff @(posedge clk_i or negedge rst_ni) begin

        if (!rst_ni) begin

            a_row1_skew <= '0;
            b_col1_skew <= '0;

        end

        else begin

            a_row1_skew <= a_row1_i;
            b_col1_skew <= b_col1_i;

        end

    end


    // ------------------------------------------------
    // PE00
    //
    // Receives A row 0 and B column 0.
    // ------------------------------------------------

    processing_element #(
        .ACC_WIDTH(ACC_WIDTH)
    ) PE00 (

        .clk_i(clk_i),
        .rst_ni(rst_ni),

        .clear_i(clear_i),
        .valid_i(valid_i),
        .precision_i(precision_i),

        .a_i(a_row0_i),
        .b_i(b_col0_i),

        .a_o(a00_to_01),
        .b_o(b00_to_10),

        .valid_o(valid00),

        .accumulator_o(c00_o)

    );


    // ------------------------------------------------
    // PE01
    //
    // Receives A from PE00.
    // Receives skewed B column 1.
    // ------------------------------------------------

    processing_element #(
        .ACC_WIDTH(ACC_WIDTH)
    ) PE01 (

        .clk_i(clk_i),
        .rst_ni(rst_ni),

        .clear_i(clear_i),
        .valid_i(valid00),
        .precision_i(precision_i),

        .a_i(a00_to_01),
        .b_i(b_col1_skew),

        .a_o(a01_unused),
        .b_o(b01_to_11),

        .valid_o(valid01),

        .accumulator_o(c01_o)

    );


    // ------------------------------------------------
    // PE10
    //
    // Receives skewed A row 1.
    // Receives B from PE00.
    // ------------------------------------------------

    processing_element #(
        .ACC_WIDTH(ACC_WIDTH)
    ) PE10 (

        .clk_i(clk_i),
        .rst_ni(rst_ni),

        .clear_i(clear_i),
        .valid_i(valid00),
        .precision_i(precision_i),

        .a_i(a_row1_skew),
        .b_i(b00_to_10),

        .a_o(a10_to_11),
        .b_o(b10_unused),

        .valid_o(valid10),

        .accumulator_o(c10_o)

    );


    // ------------------------------------------------
    // PE11
    //
    // Receives A from PE10.
    // Receives B from PE01.
    // ------------------------------------------------

    processing_element #(
        .ACC_WIDTH(ACC_WIDTH)
    ) PE11 (

        .clk_i(clk_i),
        .rst_ni(rst_ni),

        .clear_i(clear_i),
        .valid_i(valid10),
        .precision_i(precision_i),

        .a_i(a10_to_11),
        .b_i(b01_to_11),

        .a_o(a11_unused),
        .b_o(b11_unused),

        .valid_o(valid11),

        .accumulator_o(c11_o)

    );


    // ------------------------------------------------
    // Valid outputs
    // ------------------------------------------------

    assign valid00_o = valid00;
    assign valid01_o = valid01;
    assign valid10_o = valid10;
    assign valid11_o = valid11;

endmodule
