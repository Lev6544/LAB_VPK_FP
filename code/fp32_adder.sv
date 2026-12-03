

module fp32_adder (
  input  logic [31:0] i_a,
  input  logic [31:0] i_b,
  output logic [31:0] o_result
);
  logic a_less_b;
  logic [31:0] h, l;
  logic sign_h, sign_l, normal_h, normal_l;
  logic [7:0] exp_h, exp_l, exp_difference;
  logic [22:0] man_h, man_l;
  logic [23:0] impl_h, impl_l, rounded_sig;
  logic [26:0] sig_h, sig_l_aligned, normalized_sig;
  logic [27:0] value;
  logic subtract_magnitudes, zero_result, round_carry, sign_c;
  logic [4:0] k;
  logic signed [5:0] k_minus_26;
  logic signed [9:0] exp_final;
  logic signed [9:0] exp_unrounded;
  logic promote_tiny;

  fp32a_compare_magnitude u_compare (
    .i_a        ( i_a[30:0] ),
    .i_b        ( i_b[30:0] ),
    .o_a_less_b ( a_less_b )
  );
  fp32a_swap_operands u_swap (
    .i_a    ( i_a ),
    .i_b    ( i_b ),
    .i_swap ( a_less_b ),
    .o_h    ( h ),
    .o_l    ( l )
  );
  fp32a_fields u_fields_h (
    .i_word   ( h ),
    .o_sign   ( sign_h ),
    .o_exp    ( exp_h ),
    .o_frac   ( man_h ),
    .o_normal ( normal_h )
  );
  fp32a_fields u_fields_l (
    .i_word   ( l ),
    .o_sign   ( sign_l ),
    .o_exp    ( exp_l ),
    .o_frac   ( man_l ),
    .o_normal ( normal_l )
  );
  fp32a_hidden_bit u_impl_h (
    .i_frac ( man_h ),
    .o_sig  ( impl_h )
  );
  fp32a_hidden_bit u_impl_l (
    .i_frac ( man_l ),
    .o_sig  ( impl_l )
  );
  fp32a_exp_difference u_exp_difference (
    .i_eh         ( exp_h ),
    .i_el         ( exp_l ),
    .o_difference ( exp_difference )
  );
  assign sig_h = {impl_h, 3'b000};
  fp32a_shift_right_jam #(
    .WIDTH ( 27 )
  ) u_align (
    .i_data  ( {impl_l, 3'b000} ),
    .i_shift ( exp_difference ),
    .o_data  ( sig_l_aligned )
  );
  assign subtract_magnitudes = sign_h ^ sign_l;
  fp32a_sig_addsub u_addsub (
    .i_h        ( sig_h ),
    .i_l        ( sig_l_aligned ),
    .i_subtract ( subtract_magnitudes ),
    .o_value    ( value )
  );
  fp32a_msb_seeker28 u_msb (
    .i_value ( value ),
    .o_index ( k ),
    .o_zero  ( zero_result )
  );
  fp32a_sum_normalize u_normalize (
    .i_value   ( value ),
    .i_index   ( k ),
    .o_sig_grs ( normalized_sig )
  );
  fp32a_round_rne u_round (
    .i_sig_grs ( normalized_sig ),
    .o_sig     ( rounded_sig ),
    .o_carry   ( round_carry )
  );
  fp32a_index_offset u_k_offset (
    .i_index  ( k ),
    .o_offset ( k_minus_26 )
  );
  fp32a_add_exp_correct u_exp (
    .i_eh            ( exp_h ),
    .i_offset        ( k_minus_26 ),
    .i_round_carry   ( round_carry ),
    .o_exp           ( exp_final ),
    .o_exp_unrounded ( exp_unrounded )
  );
  assign promote_tiny = (exp_unrounded == 10'sd0) && (&normalized_sig[26:3]);

  assign sign_c = sign_h && ( !zero_result );
  fp32a_pack_normal u_pack (
    .i_sign          ( sign_c ),
    .i_exp           ( exp_final ),
    .i_sig           ( rounded_sig ),
    .i_zero          ( zero_result ),
    .i_promote_tiny  ( promote_tiny ),
    .i_inputs_normal ( normal_h && normal_l ),
    .o_result        ( o_result ),
    .o_invalid_input (),
    .o_overflow      (),
    .o_underflow     ()
  );
endmodule
