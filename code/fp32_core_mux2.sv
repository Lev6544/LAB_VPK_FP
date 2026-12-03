module fp32_core_mux2 (
  input  logic [31:0] i_d0,
  input  logic [31:0] i_d1,
  input  logic        i_sel,
  output logic [31:0] o_data
);
  always_comb begin
    case( i_sel )
      1'b0: o_data = i_d0;
      1'b1: o_data = i_d1;
      default: o_data = 32'd0;
    endcase
  end
endmodule
