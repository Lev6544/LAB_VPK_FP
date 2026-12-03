module fp32m_mux2 #(
  parameter integer WIDTH = 27
 )(
  input  logic [WIDTH-1:0] i_d0,
  input  logic [WIDTH-1:0] i_d1,
  input  logic             i_sel,
  output logic [WIDTH-1:0] o_data
);
  always_comb begin
    case( i_sel )
      1'b0: o_data = i_d0;
      1'b1: o_data = i_d1;
      default: o_data = '0;
    endcase
  end
endmodule
