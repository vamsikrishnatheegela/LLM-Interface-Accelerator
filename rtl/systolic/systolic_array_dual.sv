`timescale 1ns/1ps

// ============================================================
// Parameterized Output-Stationary Systolic Array
//
// Parameters:
//   N         : Array dimension (N x N)
//   ACC_WIDTH : Accumulator width
//
// Dataflow:
//   Activations -> Horizontal
//   Weights     -> Vertical
//   Accumulation -> Local PE
//
// Input packing:
//   a_rows_i[(i*8) +: 8] = A[i][k]
//   b_cols_i[(j*8) +: 8] = B[k][j]
//
// Output packing:
//   accumulators_o[((i*N+j)*ACC_WIDTH) +: ACC_WIDTH]
//
// Requirements:
//   N >= 1
//   ACC_WIDTH >= 16
// ============================================================

module systolic_array_dual #(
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

    // --------------------------------------------------------
    // Internal propagation buses
    // --------------------------------------------------------

    logic [7:0] a_bus [0:N-1][0:N];
    logic [7:0] b_bus [0:N][0:N-1];

    logic valid_bus [0:N-1][0:N];

    logic signed [ACC_WIDTH-1:0] acc_bus [0:N-1][0:N-1];


    // --------------------------------------------------------
    // ROW INPUTS
    //
    // Row 0: No delay
    // Row 1: 1-cycle delay
    // Row 2: 2-cycle delay
    // ...
    // Row i: i-cycle delay
    // --------------------------------------------------------

    generate

        for (genvar i = 0; i < N; i++) begin : GEN_A_INPUT

            if (i == 0) begin : GEN_A_DIRECT

                assign a_bus[i][0] = a_rows_i[i*8 +: 8];

                assign valid_bus[i][0] = valid_i;

            end

            else begin : GEN_A_DELAY

                logic [7:0] a_pipe [0:i-1];
                logic valid_pipe [0:i-1];

                integer p;

                always_ff @(posedge clk_i or negedge rst_ni) begin

                    if (!rst_ni) begin

                        for (p = 0; p < i; p = p + 1) begin
                            a_pipe[p] <= '0;
                            valid_pipe[p] <= 1'b0;
                        end

                    end

                    else begin

                        a_pipe[0] <= a_rows_i[i*8 +: 8];
                        valid_pipe[0] <= valid_i;

                        for (p = 1; p < i; p = p + 1) begin
                            a_pipe[p] <= a_pipe[p-1];
                            valid_pipe[p] <= valid_pipe[p-1];
                        end

                    end

                end

                assign a_bus[i][0] = a_pipe[i-1];

                assign valid_bus[i][0] = valid_pipe[i-1];

            end

        end

    endgenerate


    // --------------------------------------------------------
    // COLUMN INPUTS
    //
    // Column 0: No delay
    // Column 1: 1-cycle delay
    // Column 2: 2-cycle delay
    // ...
    // Column j: j-cycle delay
    // --------------------------------------------------------

    generate

        for (genvar j = 0; j < N; j++) begin : GEN_B_INPUT

            if (j == 0) begin : GEN_B_DIRECT

                assign b_bus[0][j] = b_cols_i[j*8 +: 8];

            end

            else begin : GEN_B_DELAY

                logic [7:0] b_pipe [0:j-1];

                integer p;

                always_ff @(posedge clk_i or negedge rst_ni) begin

                    if (!rst_ni) begin

                        for (p = 0; p < j; p = p + 1) begin
                            b_pipe[p] <= '0;
                        end

                    end

                    else begin

                        b_pipe[0] <= b_cols_i[j*8 +: 8];

                        for (p = 1; p < j; p = p + 1) begin
                            b_pipe[p] <= b_pipe[p-1];
                        end

                    end

                end

                assign b_bus[0][j] = b_pipe[j-1];

            end

        end

    endgenerate


    // --------------------------------------------------------
    // PROCESSING ELEMENT GRID
    //
    // Each PE:
    //   Receives A from left.
    //   Receives B from above.
    //   Forwards A to right.
    //   Forwards B downward.
    //   Accumulates locally.
    //
    // Valid propagates horizontally.
    // Its initial row delay aligns it with the operands.
    // --------------------------------------------------------

    generate

        for (genvar i = 0; i < N; i++) begin : GEN_ROW

            for (genvar j = 0; j < N; j++) begin : GEN_COL

                processing_element_dual #(
                    .ACC_WIDTH(ACC_WIDTH)
                ) PE (

                    .clk_i(clk_i),
                    .rst_ni(rst_ni),

                    .clear_i(clear_i),
                    .valid_i(valid_bus[i][j]),
                    .precision_i(precision_i),

                    .a_i(a_bus[i][j]),
                    .b_i(b_bus[i][j]),

                    .a_o(a_bus[i][j+1]),
                    .b_o(b_bus[i+1][j]),

                    .valid_o(valid_bus[i][j+1]),

                    .accumulator_o(acc_bus[i][j])

                );

                // Pack accumulator outputs
                assign accumulators_o[
                    (i*N+j)*ACC_WIDTH +: ACC_WIDTH
                ] = acc_bus[i][j];

                // Pack valid outputs
                assign valid_o[i*N+j] = valid_bus[i][j+1];

            end

        end

    endgenerate

endmodule
