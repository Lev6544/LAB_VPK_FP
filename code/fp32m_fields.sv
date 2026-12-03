module fp32m_fields (
  input  logic [31:0] i_word,
  output logic        o_sign,
  output logic [7:0]  o_exp,
  output logic [22:0] o_frac,
  output logic        o_normal
);
  assign o_sign = i_word[31];
  assign o_exp = i_word[30:23];
  assign o_frac = i_word[22:0];
  assign o_normal = (o_exp != 8'd0) && (o_exp != 8'd255);
endmodule
