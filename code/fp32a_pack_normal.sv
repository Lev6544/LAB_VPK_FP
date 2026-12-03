module fp32a_pack_normal (
  input  logic               i_sign,
  input  logic signed [9:0]  i_exp,
  input  logic        [23:0] i_sig,
  input  logic               i_zero,
  input  logic               i_promote_tiny,
  input  logic               i_inputs_normal,
  output logic        [31:0] o_result,
  output logic               o_invalid_input,
  output logic               o_overflow,
  output logic               o_underflow
);
  assign o_invalid_input = !i_inputs_normal;
  assign o_overflow = i_inputs_normal && !i_zero && (i_exp > 10'sd254);
  assign o_underflow = i_inputs_normal && !i_zero && !i_promote_tiny && (i_exp < 10'sd1);
  always_comb begin
    case( 1'b1 )
      o_invalid_input: o_result = 32'b0;
      i_zero: o_result = {i_sign, 31'b0};
      i_promote_tiny: o_result = {i_sign, 8'd1, 23'b0};
      o_overflow: o_result = {i_sign, 8'hff, 23'b0};
      o_underflow: o_result = {i_sign, 31'b0};
      default: o_result = {i_sign, i_exp[7:0], i_sig[22:0]};
    endcase
  end
endmodule
