module fp32_core_mux3 (
  input  logic [31:0] i_d0,
  input  logic [31:0] i_d1,
  input  logic [31:0] i_d2,
  input  logic [1:0]  i_sel,
  output logic [31:0] o_data
);
  always_comb begin
    case( i_sel )
      2'd0: o_data = i_d0;
      2'd1: o_data = i_d1;
      2'd2: o_data = i_d2;
      default: o_data = 32'd0;
    endcase
  end
endmodule
