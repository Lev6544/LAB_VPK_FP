module fp32m_exp_sum (
  input  logic [7:0] i_ea,
  input  logic [7:0] i_eb,
  output logic [8:0] o_sum
);
  assign o_sum = {1'b0, i_ea} + {1'b0, i_eb};
endmodule
