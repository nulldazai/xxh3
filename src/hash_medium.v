`include "src/utils.vh"

module hash_17to128(
    input   wire          clk,
    input   wire          rst,

    input   wire          start,

    input   wire [63:0]   seed,
    input   wire [63:0]   length,
    input   wire [1023:0] buffer,
    input   wire [1535:0] secret,

    output  reg           done,
    output  wire [63:0]   hash
);
    localparam [2:0] STATE_IDLE   = 3'b000,
                     STATE_INIT   = 3'b001,
                     STATE_PREP   = 3'b010,
                     STATE_RUN    = 3'b011,
                     STATE_DONE   = 3'b100;

    reg  [2:0]   state, next_state;

    reg  [63:0]  round;
    reg  [63:0]  offset_start, offset_end, secret_offset_a, secret_offset_b;

    reg  [63:0]  acc;

    wire [127:0] wide_a, wide_b;

    assign wide_a = `MUL128(
        (`READ_U64(buffer, offset_start)     ^ (`READ_U64(secret, secret_offset_a)     + seed)),
        (`READ_U64(buffer, offset_start + 8) ^ (`READ_U64(secret, secret_offset_a + 8) - seed))
    );

    assign wide_b = `MUL128(
        (`READ_U64(buffer, offset_end)     ^ (`READ_U64(secret, secret_offset_b)     + seed)),
        (`READ_U64(buffer, offset_end + 8) ^ (`READ_U64(secret, secret_offset_b + 8) - seed))
    );

    always @(posedge clk) begin
        if (rst) begin
            done            <= 0;

            state           <= STATE_IDLE;

            round           <= 0;
            offset_start    <= 64'd0;
            offset_end      <= 64'd0;
            secret_offset_a <= 64'd0;
            secret_offset_b <= 64'd0;
            acc             <= 64'd0;
        end else begin
            done            <= (next_state == STATE_DONE);
            state           <= next_state;

            case (state)
                STATE_IDLE: begin end

                STATE_INIT: begin
                    round <= ((length - 1) >> 5);
                    acc   <= length * 64'h9E3779B185EBCA87;
                end

                STATE_PREP: begin
                    offset_start    <= round * 16;
                    offset_end      <= length - (round * 16) - 16;
                    secret_offset_a <= round * 32;
                    secret_offset_b <= (round * 32) + 16;
                end

                STATE_RUN: begin
                    acc   <= acc + `MIXLOHI(wide_a) + `MIXLOHI(wide_b);

                    if (round != 0) round <= round - 1'b1;
                end

                STATE_DONE: begin end
                default:    begin end
            endcase
        end
    end

    always @(*) begin
        next_state = state;

        case (state)
            STATE_IDLE: if (start) next_state = STATE_INIT;
            STATE_INIT: next_state = STATE_PREP;
            STATE_PREP: next_state = STATE_RUN;
            STATE_RUN:  if (round == 0) next_state = STATE_DONE;
                        else            next_state = STATE_PREP;
            STATE_DONE: next_state = STATE_IDLE;
            default:    next_state = STATE_IDLE;
        endcase
    end

    avalanche av_h17to128(
        .mode(`AVALANCHE_H3),
        .x0(acc),
        .x1(hash)
    );
endmodule

module hash_129to240(
    input   wire          clk,
    input   wire          rst,

    input   wire          start,

    input   wire [63:0]   seed,
    input   wire [63:0]   length,
    input   wire [1919:0] buffer,
    input   wire [1535:0] secret,

    output  reg           done,
    output  wire [63:0]   hash
);
    // TODO(nulldazai): implement state machine
endmodule
