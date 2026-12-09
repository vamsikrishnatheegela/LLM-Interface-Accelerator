`timescale 1ns/1ps

module tb_quant_mac_dual_sequence;

    logic clk_i = 0;
    logic rst_ni = 0;

    logic valid_i = 0;
    logic clear_i = 0;
    logic precision_i = 0;

    logic [7:0] operand_a_i;
    logic [7:0] operand_b_i;

    logic valid_o;
    logic signed [31:0] accumulator_o;

    always #5 clk_i = ~clk_i;

    quant_mac_dual_ref #(
        .ACC_WIDTH(32)
    ) dut (
        .clk_i(clk_i),
        .rst_ni(rst_ni),
        .valid_i(valid_i),
        .clear_i(clear_i),
        .precision_i(precision_i),
        .operand_a_i(operand_a_i),
        .operand_b_i(operand_b_i),
        .valid_o(valid_o),
        .accumulator_o(accumulator_o)
    );

    task automatic check_result(
        input integer expected,
        input string test_name
    );
        begin
            #1;
            if (accumulator_o !== expected) begin
                $display(
                    "FAIL: %s | Expected=%0d Actual=%0d",
                    test_name, expected, accumulator_o
                );
                $fatal(1);
            end

            $display(
                "PASS: %s | Accumulator=%0d",
                test_name, accumulator_o
            );
        end
    endtask

    initial begin

        // Reset
        repeat (3) @(negedge clk_i);
        rst_ni = 1;

        // Test 1: INT8 multiplication
        precision_i = 0;
        operand_a_i = 8'd3;
        operand_b_i = 8'd4;
        valid_i = 1;

        @(posedge clk_i);
        check_result(12, "INT8 multiplication");

        // Test 2: Back-to-back accumulation
        @(negedge clk_i);
        operand_a_i = -8'sd2;
        operand_b_i = 8'd5;

        @(posedge clk_i);
        check_result(2, "Back-to-back accumulation");

        // Test 3: Switch to INT4
        @(negedge clk_i);
        precision_i = 1;
        operand_a_i = 8'h0F; // -1
        operand_b_i = 8'h07; // +7

        @(posedge clk_i);
        check_result(-5, "INT4 accumulation");

        // Test 4: Valid gap
        @(negedge clk_i);
        valid_i = 0;

        @(posedge clk_i);
        #1;

        if (valid_o !== 0)
            $fatal(1, "FAIL: valid_o should be low during idle");

        check_result(-5, "Accumulator holds during idle");

        // Test 5: Clear accumulator
        @(negedge clk_i);
        clear_i = 1;

        @(posedge clk_i);
        check_result(0, "Accumulator clear");

        // Test 6: Clear and valid simultaneously
        @(negedge clk_i);
        clear_i = 1;
        valid_i = 1;
        operand_a_i = 8'd2;
        operand_b_i = 8'd3;

        @(posedge clk_i);
        check_result(6, "Clear and valid priority");

        // Finish
        @(negedge clk_i);
        clear_i = 0;
        valid_i = 0;

        $display("--------------------------------");
        $display("ALL SEQUENTIAL MAC TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule
