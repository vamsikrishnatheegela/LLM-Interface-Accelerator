`timescale 1ns/1ps

module tb_systolic_array_2x2_random;

    logic clk = 0;
    logic rst_n = 0;

    logic clear_i = 0;
    logic valid_i = 0;
    logic precision_i = 0;

    logic [7:0] a_row0_i = 0;
    logic [7:0] a_row1_i = 0;
    logic [7:0] b_col0_i = 0;
    logic [7:0] b_col1_i = 0;

    logic signed [31:0] c00_o, c01_o, c10_o, c11_o;

    logic valid00_o, valid01_o, valid10_o, valid11_o;

    integer errors = 0;
    integer test_number = 0;


    // DUT
    systolic_array_2x2 #(
        .ACC_WIDTH(32)
    ) dut (
        .clk_i(clk),
        .rst_ni(rst_n),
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

    always #5 clk = ~clk;


    // Decode signed INT4 / INT8
    function automatic integer decode(
        input logic [7:0] value,
        input bit mode
    );

        integer temp;

        begin
            if (mode) begin
                temp = value[3:0];

                if (temp >= 8)
                    temp = temp - 16;
            end
            else begin
                temp = value;

                if (temp >= 128)
                    temp = temp - 256;
            end

            decode = temp;
        end

    endfunction


    // Matrix multiplication transaction
    task automatic run_matrix(
        input bit mode,

        input integer a00,
        input integer a01,
        input integer a10,
        input integer a11,

        input integer b00,
        input integer b01,
        input integer b10,
        input integer b11
    );

        integer e00, e01, e10, e11;

        begin

            test_number = test_number + 1;

            // Calculate expected matrix outputs
            e00 = decode(a00[7:0], mode) * decode(b00[7:0], mode)
                + decode(a01[7:0], mode) * decode(b10[7:0], mode);

            e01 = decode(a00[7:0], mode) * decode(b01[7:0], mode)
                + decode(a01[7:0], mode) * decode(b11[7:0], mode);

            e10 = decode(a10[7:0], mode) * decode(b00[7:0], mode)
                + decode(a11[7:0], mode) * decode(b10[7:0], mode);

            e11 = decode(a10[7:0], mode) * decode(b01[7:0], mode)
                + decode(a11[7:0], mode) * decode(b11[7:0], mode);


            // Clear accumulators
            @(negedge clk);

            valid_i = 0;
            clear_i = 1;

            @(posedge clk);
            #1;

            @(negedge clk);

            clear_i = 0;
            precision_i = mode;


            // k = 0
            valid_i = 1;

            a_row0_i = a00[7:0];
            a_row1_i = a10[7:0];

            b_col0_i = b00[7:0];
            b_col1_i = b01[7:0];


            // k = 1
            @(negedge clk);

            a_row0_i = a01[7:0];
            a_row1_i = a11[7:0];

            b_col0_i = b10[7:0];
            b_col1_i = b11[7:0];


            // Stop input stream
            @(negedge clk);

            valid_i = 0;

            a_row0_i = 0;
            a_row1_i = 0;

            b_col0_i = 0;
            b_col1_i = 0;


            // Drain pipeline
            repeat (2) begin
                @(posedge clk);
                #1;
            end


            // Check outputs
            if (c00_o !== e00) begin
                $error("Test %0d: C00 got=%0d expected=%0d",
                       test_number, c00_o, e00);
                errors = errors + 1;
            end

            if (c01_o !== e01) begin
                $error("Test %0d: C01 got=%0d expected=%0d",
                       test_number, c01_o, e01);
                errors = errors + 1;
            end

            if (c10_o !== e10) begin
                $error("Test %0d: C10 got=%0d expected=%0d",
                       test_number, c10_o, e10);
                errors = errors + 1;
            end

            if (c11_o !== e11) begin
                $error("Test %0d: C11 got=%0d expected=%0d",
                       test_number, c11_o, e11);
                errors = errors + 1;
            end

            if (valid11_o !== 1'b1) begin
                $error("Test %0d: Final valid missing", test_number);
                errors = errors + 1;
            end

        end

    endtask


    integer i;

    integer ra00, ra01, ra10, ra11;
    integer rb00, rb01, rb10, rb11;


    initial begin

        $display("\n====================================");
        $display(" RANDOMIZED 2x2 ARRAY VERIFICATION");
        $display("====================================");

        repeat (2) @(negedge clk);

        rst_n = 1;


        // --------------------------------------------
        // Directed INT8 test with negative operands
        // --------------------------------------------

        $display("\nINT8 NEGATIVE OPERAND TEST");

        run_matrix(
            0,
            -3, 4, -5, 6,
            7, -2, 3, 8
        );


        // --------------------------------------------
        // Directed INT4 test
        // --------------------------------------------

        $display("\nINT4 TEST");

        run_matrix(
            1,
            -8, 7, 3, -4,
            7, -8, 2, 5
        );


        // --------------------------------------------
        // Randomized INT8 tests
        // --------------------------------------------

        $display("\nRANDOMIZED INT8 TESTS");

        for (i = 0; i < 50; i = i + 1) begin

            ra00 = $urandom_range(0,255);
            ra01 = $urandom_range(0,255);
            ra10 = $urandom_range(0,255);
            ra11 = $urandom_range(0,255);

            rb00 = $urandom_range(0,255);
            rb01 = $urandom_range(0,255);
            rb10 = $urandom_range(0,255);
            rb11 = $urandom_range(0,255);

            run_matrix(
                0,
                ra00, ra01, ra10, ra11,
                rb00, rb01, rb10, rb11
            );

        end


        // --------------------------------------------
        // Randomized INT4 tests
        // --------------------------------------------

        $display("\nRANDOMIZED INT4 TESTS");

        for (i = 0; i < 50; i = i + 1) begin

            ra00 = $urandom_range(0,15);
            ra01 = $urandom_range(0,15);
            ra10 = $urandom_range(0,15);
            ra11 = $urandom_range(0,15);

            rb00 = $urandom_range(0,15);
            rb01 = $urandom_range(0,15);
            rb10 = $urandom_range(0,15);
            rb11 = $urandom_range(0,15);

            run_matrix(
                1,
                ra00, ra01, ra10, ra11,
                rb00, rb01, rb10, rb11
            );

        end


        // --------------------------------------------
        // Final result
        // --------------------------------------------

        $display("\n====================================");

        if (errors == 0) begin

            $display("ALL RANDOMIZED MATRIX TESTS PASSED");
            $display("Total matrices tested: %0d", test_number);

            $display("====================================");

            $finish;

        end
        else begin

            $display("VERIFICATION FAILED");
            $display("Total errors: %0d", errors);

            $display("====================================");

            $fatal(1);

        end

    end

endmodule
