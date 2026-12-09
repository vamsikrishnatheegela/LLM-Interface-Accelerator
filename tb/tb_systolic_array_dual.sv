`timescale 1ns/1ps

module tb_systolic_array_parameterized #(
    parameter int N = 2,
    parameter int ACC_WIDTH = 32
);

    localparam int MAX_K = 16;

    logic clk_i = 0;
    logic rst_ni = 0;

    logic clear_i = 0;
    logic valid_i = 0;
    logic precision_i = 0;

    logic [N*8-1:0] a_rows_i;
    logic [N*8-1:0] b_cols_i;

    logic [N*N*ACC_WIDTH-1:0] accumulators_o;
    logic [N*N-1:0] valid_o;

    integer A [0:N-1][0:MAX_K-1];
    integer B [0:MAX_K-1][0:N-1];

    integer expected [0:N-1][0:N-1];

    integer test_count;

    systolic_array_dual #(
        .N(N),
        .ACC_WIDTH(ACC_WIDTH)
    ) DUT (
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

    always #5 clk_i = ~clk_i;


    // =====================================================
    // MATRIX MULTIPLICATION TEST
    // =====================================================

    task automatic run_case(
        input integer K,
        input logic mode
    );

        integer i, j, k;
        integer gap_choice;

        begin

            precision_i = mode;

            // ---------------------------------------------
            // Generate random matrices
            // ---------------------------------------------

            for (i = 0; i < N; i = i + 1) begin
                for (k = 0; k < K; k = k + 1) begin

                    if (mode == 0)
                        A[i][k] = $urandom_range(0,255) - 128;
                    else
                        A[i][k] = $urandom_range(0,15) - 8;

                end
            end

            for (k = 0; k < K; k = k + 1) begin
                for (j = 0; j < N; j = j + 1) begin

                    if (mode == 0)
                        B[k][j] = $urandom_range(0,255) - 128;
                    else
                        B[k][j] = $urandom_range(0,15) - 8;

                end
            end


            // ---------------------------------------------
            // Calculate golden reference
            // ---------------------------------------------

            for (i = 0; i < N; i = i + 1) begin
                for (j = 0; j < N; j = j + 1) begin

                    expected[i][j] = 0;

                    for (k = 0; k < K; k = k + 1) begin

                        expected[i][j] =
                            expected[i][j] +
                            A[i][k] * B[k][j];

                    end

                end
            end


            // ---------------------------------------------
            // Clear previous accumulation
            // ---------------------------------------------

            @(negedge clk_i);

            valid_i = 0;
            clear_i = 1;

            @(negedge clk_i);

            clear_i = 0;


            // ---------------------------------------------
            // Send K input transactions
            // ---------------------------------------------

            for (k = 0; k < K; k = k + 1) begin

                gap_choice = $urandom_range(0,2);

                // Random valid gap
                if (gap_choice == 0) begin

                    @(negedge clk_i);
                    valid_i = 0;

                end

                @(negedge clk_i);

                // Pack activation rows
                for (i = 0; i < N; i = i + 1) begin

                    a_rows_i[i*8 +: 8] = A[i][k];

                end

                // Pack weight columns
                for (j = 0; j < N; j = j + 1) begin

                    b_cols_i[j*8 +: 8] = B[k][j];

                end

                valid_i = 1;

            end


            // ---------------------------------------------
            // Stop input stream
            // ---------------------------------------------

            @(negedge clk_i);

            valid_i = 0;


            // ---------------------------------------------
            // Drain pipeline
            // ---------------------------------------------

            repeat (2*N + 2) @(posedge clk_i);

            #1;


            // ---------------------------------------------
            // Compare every PE output
            // ---------------------------------------------

            for (i = 0; i < N; i = i + 1) begin

                for (j = 0; j < N; j = j + 1) begin

                    if (
                        $signed(
                            accumulators_o[
                                (i*N+j)*ACC_WIDTH +: ACC_WIDTH
                            ]
                        ) !== expected[i][j]
                    ) begin

                        $display("\nFAIL: N=%0d K=%0d MODE=%0d",
                            N, K, mode);

                        $display("PE[%0d][%0d]", i, j);

                        $display("Expected: %0d",
                            expected[i][j]);

                        $display("Actual: %0d",
                            $signed(
                                accumulators_o[
                                    (i*N+j)*ACC_WIDTH +: ACC_WIDTH
                                ]
                            ));

                        $fatal(1, "MATRIX MULTIPLICATION FAILED");

                    end

                end

            end


            // Verify all valid signals have drained
            if (valid_o !== '0) begin

                $fatal(1,
                    "Valid pipeline did not drain for N=%0d K=%0d",
                    N, K);

            end

            test_count = test_count + 1;

            $display("PASS: N=%0d K=%0d MODE=%s",
                N, K, mode ? "INT4" : "INT8");

        end

    endtask


    // =====================================================
    // MAIN TEST
    // =====================================================

    initial begin

        $display("\n=======================================");
        $display(" PARAMETERIZED SYSTOLIC ARRAY TEST");
        $display("=======================================");

        $display("Array dimension: %0d x %0d", N, N);
        $display("Processing elements: %0d", N*N);

        test_count = 0;

        a_rows_i = '0;
        b_cols_i = '0;

        repeat (3) @(negedge clk_i);

        rst_ni = 1;


        // INT8 tests
        run_case(1, 0);
        run_case(2, 0);
        run_case(4, 0);
        run_case(8, 0);
        run_case(16, 0);


        // INT4 tests
        run_case(1, 1);
        run_case(2, 1);
        run_case(4, 1);
        run_case(8, 1);
        run_case(16, 1);


        $display("\n=======================================");
        $display(" ALL PARAMETERIZED ARRAY TESTS PASSED");
        $display("Array: %0d x %0d", N, N);
        $display("Total tests: %0d", test_count);
        $display("=======================================");

        $finish;

    end

endmodule
