`timescale 1ns/1ps

module tb_processing_element;

    logic clk = 0;
    logic rst_n = 0;

    logic clear_i = 0;
    logic valid_i = 0;
    logic precision_i = 0;

    logic [7:0] a_i = 0;
    logic [7:0] b_i = 0;

    logic [7:0] a_o;
    logic [7:0] b_o;

    logic valid_o;

    logic signed [31:0] accumulator_o;

    integer errors = 0;


    // ------------------------------------------------
    // DUT
    // ------------------------------------------------

    processing_element #(
        .ACC_WIDTH(32)
    ) dut (

        .clk_i(clk),
        .rst_ni(rst_n),

        .clear_i(clear_i),
        .valid_i(valid_i),
        .precision_i(precision_i),

        .a_i(a_i),
        .b_i(b_i),

        .a_o(a_o),
        .b_o(b_o),

        .valid_o(valid_o),

        .accumulator_o(accumulator_o)

    );


    // Clock generation
    always #5 clk = ~clk;


    // ------------------------------------------------
    // Check accumulated output
    // ------------------------------------------------

    task automatic check_accumulator(
        input integer expected,
        input string test_name
    );

        begin

            if (accumulator_o !== expected) begin

                $error(
                    "%s FAILED: Got=%0d Expected=%0d",
                    test_name,
                    accumulator_o,
                    expected
                );

                errors = errors + 1;

            end

            else begin

                $display(
                    "PASS: %s | Accumulator=%0d",
                    test_name,
                    accumulator_o
                );

            end

        end

    endtask


    // ------------------------------------------------
    // Main test sequence
    // ------------------------------------------------

    initial begin

        $display("\n====================================");
        $display(" PROCESSING ELEMENT VERIFICATION");
        $display("====================================");


        // ============================================
        // TEST 1: RESET
        // ============================================

        repeat (2) @(negedge clk);

        rst_n = 1'b1;

        @(posedge clk);
        #1;

        check_accumulator(0, "Initial reset");

        if (valid_o !== 1'b0) begin

            $error("Valid output not reset");

            errors = errors + 1;

        end


        // ============================================
        // TEST 2: INT8 MULTIPLICATION
        // ============================================

        $display("\nTEST 2: INT8 MAC");

        @(negedge clk);

        precision_i = 1'b0;
        valid_i = 1'b1;

        a_i = -3;
        b_i = 7;

        @(posedge clk);
        #1;

        check_accumulator(-21, "INT8 multiplication");

        if (a_o !== 8'hFD || b_o !== 8'h07) begin

            $error("Operand forwarding failed");

            errors = errors + 1;

        end

        if (valid_o !== 1'b1) begin

            $error("Valid forwarding failed");

            errors = errors + 1;

        end


        // Deassert valid
        @(negedge clk);

        valid_i = 1'b0;

        @(posedge clk);
        #1;

        if (valid_o !== 1'b0) begin

            $error("Valid deassertion failed");

            errors = errors + 1;

        end


        // ============================================
        // TEST 3: ACCUMULATION
        // ============================================

        $display("\nTEST 3: ACCUMULATION");

        @(negedge clk);

        valid_i = 1'b1;

        a_i = 12;
        b_i = 5;

        @(posedge clk);
        #1;

        check_accumulator(39, "Accumulation");

        @(negedge clk);

        valid_i = 1'b0;


        // ============================================
        // TEST 4: INT4 OPERATION
        // ============================================

        $display("\nTEST 4: INT4 OPERATION");

        @(negedge clk);

        clear_i = 1'b1;
        valid_i = 1'b0;

        @(posedge clk);
        #1;

        check_accumulator(0, "Accumulator clear");

        @(negedge clk);

        clear_i = 1'b0;
        precision_i = 1'b1;

        valid_i = 1'b1;

        a_i = -8;
        b_i = 7;

        @(posedge clk);
        #1;

        check_accumulator(-56, "INT4 multiplication");


        // ============================================
        // TEST 5: BACK-TO-BACK OPERATIONS
        // ============================================

        $display("\nTEST 5: BACK-TO-BACK OPERATIONS");

        @(negedge clk);

        clear_i = 1'b1;
        valid_i = 1'b0;

        @(posedge clk);
        #1;

        @(negedge clk);

        clear_i = 1'b0;
        precision_i = 1'b0;

        // First transaction
        valid_i = 1'b1;
        a_i = 2;
        b_i = 3;

        @(posedge clk);
        #1;

        check_accumulator(6, "Back-to-back transaction 1");

        // Second transaction: no valid bubble
        @(negedge clk);

        a_i = -1;
        b_i = 4;

        @(posedge clk);
        #1;

        check_accumulator(2, "Back-to-back transaction 2");

        // Third transaction
        @(negedge clk);

        a_i = 5;
        b_i = 2;

        @(posedge clk);
        #1;

        check_accumulator(12, "Back-to-back transaction 3");

        // End stream
        @(negedge clk);

        valid_i = 1'b0;

        @(posedge clk);
        #1;

        if (valid_o !== 1'b0) begin

            $error("Back-to-back valid did not deassert");

            errors = errors + 1;

        end


        // ============================================
        // FINAL RESULT
        // ============================================

        $display("\n====================================");

        if (errors == 0) begin

            $display("ALL PE TESTS PASSED");

            $display("====================================");

            $finish;

        end

        else begin

            $display("PE VERIFICATION FAILED");

            $display("Total errors: %0d", errors);

            $display("====================================");

            $fatal(1);

        end

    end

endmodule
