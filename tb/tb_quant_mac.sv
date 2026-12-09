`timescale 1ns/1ps
module tb_quant_mac;
 logic clk=0,rst_n=0,valid_i=0,clear_i=0,precision_i=0;
 logic [7:0] a_i=0,b_i=0; logic valid_o; logic signed [31:0] accumulator_o; integer errors=0;
 quant_mac #(.ACC_WIDTH(32)) dut(.clk_i(clk),.rst_ni(rst_n),.valid_i(valid_i),.clear_i(clear_i),.precision_i(precision_i),.operand_a_i(a_i),.operand_b_i(b_i),.valid_o(valid_o),.accumulator_o(accumulator_o));
 always #5 clk=~clk;
 task automatic transact(input bit mode,input integer a,input integer b,input integer expected);
  begin
   @(negedge clk); precision_i=mode; a_i=a[7:0]; b_i=b[7:0]; valid_i=1;
   @(posedge clk); #1;
   if(accumulator_o!==expected) begin $error("got=%0d expected=%0d",accumulator_o,expected); errors=errors+1; end
   if(valid_o!==1'b1) begin $error("valid missing"); errors=errors+1; end
   @(negedge clk); valid_i=0; #1;
   if(valid_o!==1'b0) begin $error("valid did not deassert"); errors=errors+1; end
  end
 endtask
 initial begin
  repeat(2) @(negedge clk); rst_n=1; @(negedge clk);
  transact(0,-3,7,-21); transact(0,12,5,39);
  @(negedge clk); clear_i=1; @(posedge clk); #1; if(accumulator_o!==0) begin $error("clear failed"); errors=errors+1; end
  @(negedge clk); clear_i=0; transact(1,-8,7,-56); transact(1,-1,-2,-54);
  @(negedge clk); clear_i=1; @(posedge clk); #1; @(negedge clk); clear_i=0; transact(1,7,15,-7);
  if(errors==0) begin $display("PASS: quant_mac directed tests"); $finish; end else $fatal(1,"FAIL: %0d errors",errors);
 end
endmodule
