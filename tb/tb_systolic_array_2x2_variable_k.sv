`timescale 1ns/1ps

module tb_systolic_array_2x2_variable_k;

    logic clk_i = 0;
    logic rst_ni = 0;
    logic clear_i = 0;
    logic valid_i = 0;
    logic precision_i = 0;

    logic [7:0] a_row0_i, a_row1_i;
    logic [7:0] b_col0_i, b_col1_i;

    logic signed [31:0] c00_o, c01_o, c10_o, c11_o;
    logic valid00_o, valid01_o, valid10_o, valid11_o;

    integer A0[0:31];
    integer A1[0:31];
    integer B0[0:31];
    integer B1[0:31];

    integer exp00, exp01, exp10, exp11;
    integer k, i;

    systolic_array_2x2 DUT (
        .clk_i(clk_i),
        .rst_ni(rst_ni),
        .clear_i(clear_i),
        .valid_i(valid_i),
        .precision_i(precision_i),

        .a_row0_i(a_row0_i),
        .a_row1_i(a_row1_i),
        .b_col0_i(b_col0_i),
        .b_col1_i(b_col1_i),

        .c00_o(c00_o),
        .c01_o(c01_o),
        .c10_o(c10_o),
        .c11_o(c11_o),

        .valid00_o(valid00_o),
        .valid01_o(valid01_o),
        .valid10_o(valid10_o),
        .valid11_o(valid11_o)
    );

    always #5 clk_i = ~clk_i;

    task automatic run_case(
        input integer K,
        input logic mode
    );

        integer j;

        begin

            precision_i = mode;

            exp00 = 0;
            exp01 = 0;
            exp10 = 0;
            exp11 = 0;

            // Generate random matrix operands
            for (j = 0; j < K; j = j + 1) begin

                if (mode == 1'b0) begin
                    A0[j] = $urandom_range(0,255) - 128;
                    A1[j] = $urandom_range(0,255) - 128;
                    B0[j] = $urandom_range(0,255) - 128;
                    B1[j] = $urandom_range(0,255) - 128;
                end
                else begin
                    A0[j] = $urandom_range(0,15) - 8;
                    A1[j] = $urandom_range(0,15) - 8;
                    B0[j] = $urandom_range(0,15) - 8;
                    B1[j] = $urandom_range(0,15) - 8;
                end

                exp00 = exp00 + A0[j]*B0[j];
                exp01 = exp01 + A0[j]*B1[j];
                exp10 = exp10 + A1[j]*B0[j];
                exp11 = exp11 + A1[j]*B1[j];

            end

            // Clear previous accumulation
            @(negedge clk_i);
            valid_i = 0;
            clear_i = 1;

            @(negedge clk_i);
            clear_i = 0;

            // Send K input transactions
            for (j = 0; j < K; j = j + 1) begin

                // Insert random valid gaps
                if ($urandom_range(0,2) == 0) begin
                    @(negedge clk_i);
                    valid_i = 0;
                end

                @(negedge clk_i);

                valid_i = 1;

                a_row0_i = A0[j];
                a_row1_i = A1[j];

                b_col0_i = B0[j];
                b_col1_i = B1[j];

            end

            // Stop input stream
            @(negedge clk_i);
            valid_i = 0;

            // Drain the systolic pipeline
            repeat (4) @(posedge clk_i);
            #1;

            // Compare actual and expected results
            if (c00_o !== exp00 ||
                c01_o !== exp01 ||
                c10_o !== exp10 ||
                c11_o !== exp11) begin

                $display("FAIL: K=%0d MODE=%0d", K, mode);

                $display("Expected: %0d %0d %0d %0d",
                    exp00, exp01, exp10, exp11);

                $display("Actual:   %0d %0d %0d %0d",
                    c00_o, c01_o, c10_o, c11_o);

                $fatal(1, "VARIABLE-K TEST FAILED");

            end

            $display("PASS: K=%0d MODE=%s",
                K, mode ? "INT4" : "INT8");

        end

    endtask


    initial begin

        $display("\n======================================");
        $display(" VARIABLE-K SYSTOLIC ARRAY TEST");
        $display("======================================");

        a_row0_i = 0;
        a_row1_i = 0;
        b_col0_i = 0;
        b_col1_i = 0;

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

        $display("\n======================================");
        $display(" ALL VARIABLE-K TESTS PASSED");
        $display("======================================");

        $finish;

    end

endmodule
