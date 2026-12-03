module fp32a_compare_magnitude (
  input  logic [30:0] i_a,
  input  logic [30:0] i_b,
  output logic        o_a_less_b
);
  logic [31:0] difference;
  assign difference = {1'b0, i_a} - {1'b0, i_b};
  assign o_a_less_b = difference[31];
endmodule
