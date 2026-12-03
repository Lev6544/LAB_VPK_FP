module fp32m_product_slices (
  input  logic [47:0] i_product,
  output logic [26:0] o_high,
  output logic [26:0] o_low,
  output logic        o_n
);
  assign o_high = {i_product[47:24], i_product[23],
           i_product[22], (|i_product[21:0])};
  assign o_low = {i_product[46:23], i_product[22],
          i_product[21], (|i_product[20:0])};
  assign o_n = i_product[47];
endmodule
