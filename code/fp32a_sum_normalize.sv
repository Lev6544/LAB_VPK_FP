module fp32a_sum_normalize (
  input  logic [27:0] i_value,
  input  logic [4:0]  i_index,
  output logic [26:0] o_sig_grs
);
  logic [4:0] left_amount;
  always_comb begin
    left_amount = 5'd0;
    if( i_index < 5'd26 ) left_amount = 5'd26 - i_index;
    case( i_index )
      5'd27: o_sig_grs = {i_value[27:2], (i_value[1] | i_value[0])};
      default: o_sig_grs = i_value[26:0] << left_amount;
    endcase
  end
endmodule
