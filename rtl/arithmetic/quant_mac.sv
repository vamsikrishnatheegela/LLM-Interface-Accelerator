`timescale 1ns/1ps
// Signed INT4/INT8 MAC. precision_i=0: INT8; precision_i=1: signed low-nibble INT4.
// Accumulator wraps modulo 2^ACC_WIDTH. valid_o is a one-cycle registered pulse.
module quant_mac #(parameter int ACC_WIDTH=32) (
 input logic clk_i, rst_ni, valid_i, clear_i, precision_i,
 input logic [7:0] operand_a_i, operand_b_i,
 output logic valid_o,
 output logic signed [ACC_WIDTH-1:0] accumulator_o
);
 logic signed [7:0] a_s,b_s;
 logic signed [15:0] product_s;
 logic signed [ACC_WIDTH-1:0] product_ext;
 always_comb begin
  if (precision_i) begin
   a_s={{4{operand_a_i[3]}},operand_a_i[3:0]};
   b_s={{4{operand_b_i[3]}},operand_b_i[3:0]};
  end else begin
   a_s=$signed(operand_a_i); b_s=$signed(operand_b_i);
  end
  product_s=a_s*b_s;
  product_ext={{(ACC_WIDTH-16){product_s[15]}},product_s};
 end
 always_ff @(posedge clk_i or negedge rst_ni) begin
  if (!rst_ni) begin accumulator_o<='0; valid_o<=1'b0; end
  else begin
   valid_o<=1'b0;
   if (clear_i) accumulator_o<='0;
   if (valid_i) begin accumulator_o<=accumulator_o+product_ext; valid_o<=1'b1; end
  end
 end
endmodule
