`timescale 1ns/1ps

module tb_quant_mac;

    logic clk = 0;
    logic rst_n = 0;

    logic valid_i = 0;
    logic clear_i = 0;
    logic precision_i = 0;

    logic [7:0] a_i = 0;
    logic [7:0] b_i = 0;

    logic valid_o;
    logic signed [31:0] accumulator_o;

    integer errors = 0;
    integer i;

    // Independent reference accumulator
    integer signed model_acc = 0;

    // DUT
    quant_mac #(
        .ACC_WIDTH(32)
    ) dut (
        .clk_i(clk),
        .rst_ni(rst_n),
        .valid_i(valid_i),
        .clear_i(clear_i),
        .precision_i(precision_i),
        .operand_a_i(a_i),
        .operand_b_i(b_i),
        .valid_o(valid_o),
        .accumulator_o(accumulator_o)
    );

    // 10 ns clock
    always #5 clk = ~clk;


    // ------------------------------------------------
    // Decode signed INT4 / INT8 operands
    // ------------------------------------------------

    function automatic integer decode_operand(
        input integer value,
        input bit int4_mode
    );

        integer temp;

        begin

            if (int4_mode) begin

                temp = value & 15;

                if (temp >= 8)
                    temp = temp - 16;

            end
            else begin

                temp = value & 255;

                if (temp >= 128)
                    temp = temp - 256;

            end

            decode_operand = temp;

        end

    endfunction


    // ------------------------------------------------
    // MAC transaction with reference-model checking
    // ------------------------------------------------

    task automatic transact(
        input bit mode,
        input integer a,
        input integer b,
        input bit verbose
    );

        integer signed expected;

        begin

            @(negedge clk);

            precision_i = mode;
            a_i = a[7:0];
            b_i = b[7:0];
            valid_i = 1'b1;

            // Update reference model
            model_acc = model_acc +
                        decode_operand(a, mode) *
                        decode_operand(b, mode);

            expected = model_acc;

            @(posedge clk);
            #1;

            // Check accumulator
            if (accumulator_o !== expected) begin

                $error(
                    "MAC mismatch: A=%0d B=%0d Mode=%0d Got=%0d Expected=%0d",
                    a, b, mode, accumulator_o, expected
                );

                errors = errors + 1;

            end
            else if (verbose) begin

                $display(
                    "PASS: A=%0d B=%0d Mode=%0d Acc=%0d",
                    decode_operand(a, mode),
                    decode_operand(b, mode),
                    mode,
                    accumulator_o
                );

            end

            // Check valid
            if (valid_o !== 1'b1) begin

                $error("valid_o assertion failed");

                errors = errors + 1;

            end

            // Deassert valid
            @(negedge clk);
            valid_i = 1'b0;

            @(posedge clk);
            #1;

            if (valid_o !== 1'b0) begin

                $error("valid_o deassertion failed");

                errors = errors + 1;

            end

        end

    endtask


    // ------------------------------------------------
    // Clear accumulator
    // ------------------------------------------------

    task automatic clear_accumulator;

        begin

            @(negedge clk);

            clear_i = 1'b1;
            valid_i = 1'b0;

            @(posedge clk);
            #1;

            model_acc = 0;

            if (accumulator_o !== 0) begin

                $error(
                    "Accumulator clear failed: Got=%0d",
                    accumulator_o
                );

                errors = errors + 1;

            end
            else begin

                $display("PASS: Accumulator cleared");

            end

            @(negedge clk);
            clear_i = 1'b0;

        end

    endtask


    // ------------------------------------------------
    // Main test sequence
    // ------------------------------------------------

    initial begin

        $display("\n====================================");
        $display(" EXTENDED QUANTIZED MAC VERIFICATION");
        $display("====================================");

        // Initial reset
        repeat (2) @(negedge clk);

        rst_n = 1'b1;

        @(negedge clk);


        // ============================================
        // TEST 1: INT8 CORNER CASES
        // ============================================

        $display("\nTEST 1: INT8 CORNER CASES");

        clear_accumulator();

        transact(0, -128, -128, 1);
        transact(0, 127, 127, 1);
        transact(0, -128, 127, 1);
        transact(0, 127, -128, 1);
        transact(0, 0, 127, 1);


        // ============================================
        // TEST 2: INT4 CORNER CASES
        // ============================================

        $display("\nTEST 2: INT4 CORNER CASES");

        clear_accumulator();

        transact(1, -8, -8, 1);
        transact(1, 7, 7, 1);
        transact(1, -8, 7, 1);
        transact(1, 7, -8, 1);
        transact(1, 0, 7, 1);
        transact(1, 7, 15, 1);


        // ============================================
        // TEST 3: CONSECUTIVE MAC OPERATIONS
        // ============================================

        $display("\nTEST 3: CONSECUTIVE MAC OPERATIONS");

        clear_accumulator();

        for (i = 0; i < 20; i = i + 1) begin

            transact(
                1'b0,
                (i % 10) - 5,
                (i % 7) - 3,
                0
            );

        end

        $display("Consecutive MAC sequence completed");


        // ============================================
        // TEST 4: RESET DURING OPERATION
        // ============================================

        $display("\nTEST 4: RESET DURING OPERATION");

        transact(0, 10, 10, 1);

        // Assert asynchronous reset
        #2 rst_n = 1'b0;

        model_acc = 0;

        #1;

        if (accumulator_o !== 0) begin

            $error("Asynchronous reset failed");

            errors = errors + 1;

        end
        else begin

            $display("PASS: Asynchronous reset");

        end

        if (valid_o !== 1'b0) begin

            $error("valid_o did not reset");

            errors = errors + 1;

        end

        // Release reset
        @(negedge clk);
        rst_n = 1'b1;

        @(negedge clk);


        // ============================================
        // TEST 5: CLEAR AND VALID SIMULTANEOUSLY
        // ============================================

        $display("\nTEST 5: CLEAR AND VALID PRIORITY");

        clear_accumulator();

        @(negedge clk);

        clear_i = 1'b1;
        valid_i = 1'b1;

        precision_i = 1'b0;
        a_i = 8'd3;
        b_i = 8'd4;

        // RTL gives valid_i priority over clear_i
        model_acc = 12;

        @(posedge clk);
        #1;

        if (accumulator_o !== 12) begin

            $error(
                "Clear/valid priority mismatch: Got=%0d",
                accumulator_o
            );

            errors = errors + 1;

        end
        else begin

            $display("PASS: Valid operation takes priority over clear");

        end

        @(negedge clk);

        clear_i = 1'b0;
        valid_i = 1'b0;

        @(posedge clk);
        #1;


        // ============================================
        // TEST 6: RANDOMIZED MAC OPERATIONS
        // ============================================

        $display("\nTEST 6: RANDOMIZED TESTING");

        clear_accumulator();

        for (i = 0; i < 1000; i = i + 1) begin

            transact(
                $urandom_range(0, 1),
                $urandom_range(-128, 127),
                $urandom_range(-128, 127),
                0
            );

        end

        $display("1000 randomized transactions completed");


        // ============================================
        // TEST 7: ACCUMULATOR OVERFLOW
        // ============================================

        $display("\nTEST 7: ACCUMULATOR OVERFLOW");

        clear_accumulator();

        // 133145 * (127 * 127) exceeds signed 32-bit range.
        // The RTL accumulator wraps modulo 2^32.
        for (i = 0; i < 133145; i = i + 1) begin

            transact(0, 127, 127, 0);

        end

        $display(
            "Overflow test completed: Accumulator=%0d",
            accumulator_o
        );


        // ============================================
        // FINAL RESULT
        // ============================================

        $display("\n====================================");

        if (errors == 0) begin

            $display("ALL EXTENDED TESTS PASSED");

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
