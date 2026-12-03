module fp32m_mult24 (
  input  logic [23:0] i_a,
  input  logic [23:0] i_b,
  output logic [47:0] o_product
);
  assign o_product = i_a * i_b;
endmodule
