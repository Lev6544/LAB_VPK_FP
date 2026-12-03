module fp32a_round_rne (
  input  logic [26:0] i_sig_grs,
  output logic [23:0] o_sig,
  output logic        o_carry
);
  logic increment;
  logic [24:0] rounded;
  assign increment = i_sig_grs[2] &&
             (i_sig_grs[1] || i_sig_grs[0] || i_sig_grs[3]);
  assign rounded = {1'b0, i_sig_grs[26:3]} + {24'b0, increment};
  assign o_carry = rounded[24];
  always_comb begin
    case( rounded[24] )
      1'b0: o_sig = rounded[23:0];
      1'b1: o_sig = rounded[24:1];
      default: o_sig = '0;
    endcase
  end
endmodule
