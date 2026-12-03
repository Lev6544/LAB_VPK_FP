module fp32a_swap_operands (
  input  logic [31:0] i_a,
  input  logic [31:0] i_b,
  input  logic        i_swap,
  output logic [31:0] o_h,
  output logic [31:0] o_l
);
  always_comb begin
    case( i_swap )
      1'b0: begin o_h = i_a; o_l = i_b; end
      1'b1: begin o_h = i_b; o_l = i_a; end
      default: begin o_h = '0; o_l = '0; end
    endcase
  end
endmodule
