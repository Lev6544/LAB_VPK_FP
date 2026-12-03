module fp32_core_control (
  input  logic       i_clk,
  input  logic       i_srst,

  input  logic       i_start,
  input  logic [3:0] i_operation,
  input  logic [3:0] i_operation_q,

  output logic       o_ready,
  output logic       o_busy,
  output logic       o_accept,
  output logic       o_load_temp,
  output logic       o_commit,

  output logic       o_mul_a_sel,
  output logic       o_mul_b_sel,
  output logic [1:0] o_add_a_sel,
  output logic [1:0] o_add_b_sel,
  output logic       o_result_sel
);
  localparam logic [3:0] ADD     = 4'd0;
  localparam logic [3:0] MUL     = 4'd1;
  localparam logic [3:0] ADD_MUL = 4'd2;
  localparam logic [3:0] MUL_ADD = 4'd3;
  localparam logic [3:0] MAC     = 4'd4;

  typedef enum logic [1:0] {
    IDLE_S   = 2'd0,
    FIRST_S  = 2'd1,
    SECOND_S = 2'd2
  } state_t;

  state_t state, next_state;
  logic valid_operation;

  assign o_ready = ( state == IDLE_S );
  assign o_busy  = ( state != IDLE_S );

  always_comb begin
    case( i_operation )
      ADD, MUL, ADD_MUL, MUL_ADD, MAC: valid_operation = 1'b1;
      default:                        valid_operation = 1'b0;
    endcase
  end

  always_ff @( posedge i_clk ) begin
    if( i_srst )
      state <= IDLE_S;
    else
      state <= next_state;
  end

  always_comb begin
    next_state = IDLE_S;
    case( state )
      IDLE_S: begin
        if( i_start && valid_operation )
          next_state = FIRST_S;
      end

      FIRST_S: begin
        case( i_operation_q )
          ADD_MUL, MUL_ADD, MAC: next_state = SECOND_S;
          default:               next_state = IDLE_S;
        endcase
      end

      default: next_state = IDLE_S;
    endcase
  end

  always_comb begin
    o_accept     = 1'b0;
    o_load_temp  = 1'b0;
    o_commit     = 1'b0;
    o_mul_a_sel  = 1'b0;
    o_mul_b_sel  = 1'b0;
    o_add_a_sel  = 2'd0;
    o_add_b_sel  = 2'd0;
    o_result_sel = 1'b0;

    case( state )
      IDLE_S: begin
        if( i_start && valid_operation )
          o_accept = 1'b1;
      end

      FIRST_S: begin
        case( i_operation_q )
          ADD: begin
            o_result_sel = 1'b1;
            o_commit     = 1'b1;
          end

          MUL: o_commit = 1'b1;

          ADD_MUL: begin
            o_result_sel = 1'b1;
            o_load_temp  = 1'b1;
          end

          MUL_ADD, MAC: o_load_temp = 1'b1;

          default: begin end
        endcase
      end

      SECOND_S: begin
        case( i_operation_q )
          ADD_MUL: begin
            o_mul_a_sel = 1'b1;
            o_mul_b_sel = 1'b1;
            o_commit    = 1'b1;
          end

          MUL_ADD: begin
            o_add_a_sel  = 2'd1;
            o_add_b_sel  = 2'd1;
            o_result_sel = 1'b1;
            o_commit     = 1'b1;
          end

          MAC: begin
            o_add_a_sel  = 2'd2;
            o_add_b_sel  = 2'd2;
            o_result_sel = 1'b1;
            o_commit     = 1'b1;
          end

          default: begin end
        endcase
      end

      default: begin end
    endcase
  end
endmodule
