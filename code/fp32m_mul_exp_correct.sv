module fp32m_mul_exp_correct (
  input  logic signed [9:0] i_exp,
  input  logic              i_n,
  input  logic              i_round_carry,
  output logic        [1:0] o_correction,
  output logic signed [9:0] o_exp,
  output logic signed [9:0] o_exp_unrounded
);
  assign o_correction = {1'b0, i_n} + {1'b0, i_round_carry};
  assign o_exp = i_exp + $signed({8'b0, o_correction});
  assign o_exp_unrounded = i_exp + $signed({9'b0, i_n});
endmodule
