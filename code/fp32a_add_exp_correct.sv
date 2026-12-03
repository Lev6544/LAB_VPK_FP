module fp32a_add_exp_correct (
  input  logic        [7:0] i_eh,
  input  logic signed [5:0] i_offset,
  input  logic              i_round_carry,
  output logic signed [9:0] o_exp,
  output logic signed [9:0] o_exp_unrounded
);
  assign o_exp_unrounded = $signed({2'b0, i_eh}) +
              $signed({{4{i_offset[5]}}, i_offset});
  assign o_exp = o_exp_unrounded + $signed({9'b0, i_round_carry});
endmodule
