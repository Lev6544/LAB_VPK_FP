module fp32a_sig_addsub (
  input  logic [26:0] i_h,
  input  logic [26:0] i_l,
  input  logic        i_subtract,
  output logic [27:0] o_value
);
  always_comb begin
    case( i_subtract )
      1'b0: o_value = {1'b0, i_h} + {1'b0, i_l};
      1'b1: o_value = {1'b0, i_h} - {1'b0, i_l};
      default: o_value = '0;
    endcase
  end
endmodule
