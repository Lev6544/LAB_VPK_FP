module fp32a_hidden_bit (
  input  logic [22:0] i_frac,
  output logic [23:0] o_sig
);
  assign o_sig = {1'b1, i_frac};
endmodule
