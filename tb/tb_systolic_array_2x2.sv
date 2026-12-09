`timescale 1ns/1ps

module tb_systolic_array_2x2;

    logic clk = 0;
    logic rst_n = 0;

    logic clear_i = 0;
    logic valid_i = 0;
    logic precision_i = 0;

    logic [7:0] a_row0_i = 0;
    logic [7:0] a_row1_i = 0;

    logic [7:0] b_col0_i = 0;
    logic [7:0] b_col1_i = 0;

    logic signed [31:0] c00_o;
    logic signed [31:0] c01_o;
    logic signed [31:0] c10_o;
    logic signed [31:0] c11_o;

    logic valid00_o;
    logic valid01_o;
    logic valid10_o;
    logic valid11_o;

    integer errors = 0;


    // ------------------------------------------------
    // DUT
    // ------------------------------------------------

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


    // ------------------------------------------------
    // Main test sequence
    // ------------------------------------------------

    initial begin

        $display("\n====================================");
        $display(" 2x2 SYSTOLIC ARRAY VERIFICATION");
        $display("====================================");


        // ============================================
        // TEST 1: RESET
        // ============================================

        repeat (2) @(negedge clk);

        rst_n = 1'b1;

        @(posedge clk);
        #1;

        if (c00_o !== 0 ||
            c01_o !== 0 ||
            c10_o !== 0 ||
            c11_o !== 0) begin

            $error("Reset failed");

            errors = errors + 1;

        end
        else begin

            $display("PASS: Initial reset");

        end


        // ============================================
        // TEST 2: MATRIX MULTIPLICATION
        // ============================================

        $display("\nTEST 2: INT8 MATRIX MULTIPLICATION");


        // Clear all accumulators while the array is idle
        @(negedge clk);

        clear_i = 1'b1;

        @(posedge clk);
        #1;

        @(negedge clk);

        clear_i = 1'b0;


        // Matrix A:
        //
        // 1  2
        // 3  4
        //
        // Matrix B:
        //
        // 5  6
        // 7  8
        //
        // Feed k=0

        valid_i = 1'b1;

        a_row0_i = 1;
        a_row1_i = 3;

        b_col0_i = 5;
        b_col1_i = 6;


        // Feed k=1 at the next cycle

        @(negedge clk);

        a_row0_i = 2;
        a_row1_i = 4;

        b_col0_i = 7;
        b_col1_i = 8;


        // End input stream

        @(negedge clk);

        valid_i = 1'b0;

        a_row0_i = 0;
        a_row1_i = 0;

        b_col0_i = 0;
        b_col1_i = 0;


        // Wait for the final operands to propagate
        repeat (2) begin
            @(posedge clk);
            #1;
        end


        // ============================================
        // TEST 3: CHECK MATRIX OUTPUTS
        // ============================================

        $display("\nTEST 3: OUTPUT VALIDATION");


        // Expected:
        //
        // C00 = 1*5 + 2*7 = 19
        // C01 = 1*6 + 2*8 = 22
        // C10 = 3*5 + 4*7 = 43
        // C11 = 3*6 + 4*8 = 50


        if (c00_o !== 19) begin

            $error("C00 mismatch: Got=%0d Expected=19", c00_o);

            errors = errors + 1;

        end
        else begin

            $display("PASS: C00 = %0d", c00_o);

        end


        if (c01_o !== 22) begin

            $error("C01 mismatch: Got=%0d Expected=22", c01_o);

            errors = errors + 1;

        end
        else begin

            $display("PASS: C01 = %0d", c01_o);

        end


        if (c10_o !== 43) begin

            $error("C10 mismatch: Got=%0d Expected=43", c10_o);

            errors = errors + 1;

        end
        else begin

            $display("PASS: C10 = %0d", c10_o);

        end


        if (c11_o !== 50) begin

            $error("C11 mismatch: Got=%0d Expected=50", c11_o);

            errors = errors + 1;

        end
        else begin

            $display("PASS: C11 = %0d", c11_o);

        end


        // ============================================
        // TEST 4: FINAL VALID SIGNAL
        // ============================================

        if (valid11_o !== 1'b1) begin

            $error("Final PE valid signal was not asserted");

            errors = errors + 1;

        end
        else begin

            $display("PASS: Final PE valid signal");
            
        end


        // ============================================
        // FINAL RESULT
        // ============================================

        $display("\n====================================");

        if (errors == 0) begin

            $display("ALL 2x2 SYSTOLIC TESTS PASSED");

            $display("====================================");

            $finish;

        end
        else begin

            $display("SYSTOLIC ARRAY VERIFICATION FAILED");

            $display("Total errors: %0d", errors);

            $display("====================================");

            $fatal(1);

        end

    end

endmodule
