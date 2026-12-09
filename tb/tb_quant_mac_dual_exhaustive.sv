`timescale 1ns/1ps

module tb_quant_mac_dual_exhaustive;

    logic clk_i = 0;
    logic rst_ni = 0;

    logic valid_i = 0;
    logic clear_i = 0;
    logic precision_i = 0;

    logic [7:0] operand_a_i;
    logic [7:0] operand_b_i;

    logic valid_o;

    logic signed [31:0] accumulator_o;

    integer ai, bi, p;
    integer expected;
    integer actual;
    integer total_tests = 0;

    logic signed [7:0] a8, b8;
    logic signed [3:0] a4, b4;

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

    initial begin

        // Reset
        repeat (3) @(posedge clk_i);

        @(negedge clk_i);
        rst_ni = 1;

        for (p = 0; p < 2; p = p + 1) begin

            precision_i = p;

            for (ai = 0; ai < 256; ai = ai + 1) begin

                for (bi = 0; bi < 256; bi = bi + 1) begin

                    operand_a_i = ai;
                    operand_b_i = bi;

                    // Clear accumulator
                    @(negedge clk_i);
                    clear_i = 1;
                    valid_i = 0;

                    @(negedge clk_i);
                    clear_i = 0;
                    valid_i = 1;

                    @(posedge clk_i);
                    #1;

                    // Calculate reference result
                    if (p == 0) begin
                        a8 = ai;
                        b8 = bi;
                        expected = a8 * b8;
                    end
                    else begin
                        a4 = ai[3:0];
                        b4 = bi[3:0];
                        expected = a4 * b4;
                    end

                    actual = accumulator_o;

                    if (actual !== expected) begin
                        $display(
                            "FAIL: precision=%0d A=%h B=%h expected=%0d actual=%0d",
                            p, ai, bi, expected, actual
                        );
                        $fatal(1);
                    end

                    if (valid_o !== 1'b1) begin
                        $display("FAIL: valid_o not asserted");
                        $fatal(1);
                    end

                    total_tests = total_tests + 1;

                end
            end

            $display(
                "Precision mode %0d completed successfully",
                p
            );

        end

        @(negedge clk_i);
        valid_i = 0;

        $display("--------------------------------");
        $display("TOTAL TESTS PASSED: %0d", total_tests);
        $display("DUAL MAC EXHAUSTIVE TEST PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule
