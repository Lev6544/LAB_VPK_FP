module fp32_multiplier (
  input  logic [31:0] i_a,
  input  logic [31:0] i_b,
  output logic [31:0] o_result
);
  logic sign_a, sign_b, normal_a, normal_b;
  logic [7:0] exp_a, exp_b;
  logic [22:0] man_a, man_b;
  logic [23:0] impl_a, impl_b, rounded_sig;
  logic [47:0] product;
  logic [26:0] slice_high, slice_low, selected_sig;
  logic n, round_carry;
  logic [8:0] exp_sum;
  logic signed [9:0] exp_without_bias, exp_final;
  logic signed [9:0] exp_unrounded;
  logic promote_tiny;
  logic [1:0] nr;
  logic sign_c;

  fp32m_fields u_fields_a (
    .i_word   ( i_a ),
    .o_sign   ( sign_a ),
    .o_exp    ( exp_a ),
    .o_frac   ( man_a ),
    .o_normal ( normal_a )
  );
  fp32m_fields u_fields_b (
    .i_word   ( i_b ),
    .o_sign   ( sign_b ),
    .o_exp    ( exp_b ),
    .o_frac   ( man_b ),
    .o_normal ( normal_b )
  );
  fp32m_hidden_bit u_impl_a (
    .i_frac ( man_a ),
    .o_sig  ( impl_a )
  );
  fp32m_hidden_bit u_impl_b (
    .i_frac ( man_b ),
    .o_sig  ( impl_b )
  );
  fp32m_mult24 u_mult (
    .i_a       ( impl_a ),
    .i_b       ( impl_b ),
    .o_product ( product )
  );
  fp32m_product_slices u_slices (
    .i_product ( product ),
    .o_high    ( slice_high ),
    .o_low     ( slice_low ),
    .o_n       ( n )
  );
  fp32m_mux2 #(
    .WIDTH ( 27 )
  ) u_norm_mux (
    .i_d0   ( slice_low ),
    .i_d1   ( slice_high ),
    .i_sel  ( n ),
    .o_data ( selected_sig )
  );
  fp32m_round_rne u_round (
    .i_sig_grs ( selected_sig ),
    .o_sig     ( rounded_sig ),
    .o_carry   ( round_carry )
  );

  assign sign_c = sign_a ^ sign_b;
  fp32m_exp_sum u_exp_sum (
    .i_ea  ( exp_a ),
    .i_eb  ( exp_b ),
    .o_sum ( exp_sum )
  );
  fp32m_bias_subtract u_bias (
    .i_sum ( exp_sum ),
    .o_exp ( exp_without_bias )
  );
  fp32m_mul_exp_correct u_nr (
    .i_exp           ( exp_without_bias ),
    .i_n             ( n ),
    .i_round_carry   ( round_carry ),
    .o_correction    ( nr ),
    .o_exp           ( exp_final ),
    .o_exp_unrounded ( exp_unrounded )
  );
// Half-ULP boundary below the minimum normal: RNE selects the even normal.
  assign promote_tiny = (exp_unrounded == 10'sd0) && (&selected_sig[26:3]);

  fp32m_pack_normal u_pack (
    .i_sign          ( sign_c ),
    .i_exp           ( exp_final ),
    .i_sig           ( rounded_sig ),
    .i_zero          ( 1'b0 ),
    .i_promote_tiny  ( promote_tiny ),
    .i_inputs_normal ( normal_a && normal_b ),
    .o_result        ( o_result ),
    .o_invalid_input (),
    .o_overflow      (),
    .o_underflow     ()
  );
endmodule
