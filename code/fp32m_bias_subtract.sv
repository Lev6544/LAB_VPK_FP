module fp32m_bias_subtract (
  input  logic        [8:0] i_sum,
  output logic signed [9:0] o_exp
);
  assign o_exp = $signed({1'b0, i_sum}) - 10'sd127;
endmodule
