module fp32a_exp_difference (
  input  logic [7:0] i_eh,
  input  logic [7:0] i_el,
  output logic [7:0] o_difference
);
  assign o_difference = i_eh - i_el;
endmodule
