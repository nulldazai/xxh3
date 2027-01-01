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
    localparam [3:0] STATE_IDLE   = 3'b000,
                     STATE_INIT   = 3'b001,
                     STATE_PREP   = 3'b010,
                     STATE_RUN    = 3'b011,
                     STATE_DONE   = 3'b100;

    reg  [2:0]   state, next_state;

    reg  [63:0]  round;
    reg  [63:0]  offset_start, offset_end, s_offset_start, s_offset_end;

    reg  [63:0]  acc;

    wire [127:0] wide_a, wide_b;

    assign wide_a = `MUL128(
        (`READ_U64(buffer, offset_start)     ^ (`READ_U64(secret, s_offset_start)     + seed)),
        (`READ_U64(buffer, offset_start + 8) ^ (`READ_U64(secret, s_offset_start + 8) - seed))
    );

    assign wide_b = `MUL128(
        (`READ_U64(buffer, offset_end)     ^ (`READ_U64(secret, s_offset_end)     + seed)),
        (`READ_U64(buffer, offset_end + 8) ^ (`READ_U64(secret, s_offset_end + 8) - seed))
    );

    always @(posedge clk) begin
        if (rst) begin
            done            <= 0;

            state           <= STATE_IDLE;

            round           <= 0;
            offset_start    <= 0;
            offset_end      <= 0;
            s_offset_start  <= 0;
            s_offset_end    <= 0;
            acc             <= 0;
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
                    s_offset_start  <= round * 32;
                    s_offset_end    <= (round * 32) + 16;
                end

                STATE_RUN: begin
                    acc <= acc + `MIXLOHI(wide_a) + `MIXLOHI(wide_b);

                    if (round != 0) round <= round - 1;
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
            STATE_RUN:  if (round != 0) next_state = STATE_PREP;
                        else            next_state = STATE_DONE;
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
    localparam [3:0] STATE_IDLE         = 3'b000,
                     STATE_INIT_A       = 3'b001,
                     STATE_INIT_B       = 3'b010,
                     STATE_ROUND_PREP   = 3'b011,
                     STATE_ROUND_RUN    = 3'b100,
                     STATE_CHUNK_PREP   = 3'b101,
                     STATE_CHUNK_RUN    = 3'b110,
                     STATE_DONE         = 3'b111;

    reg  [2:0]   state, next_state;

    reg  [63:0]  round, chunk;
    reg  [63:0]  offset, s_offset;

    reg  [63:0]  acc, acc_end;

    wire [63:0]  av_intermediate;

    wire [127:0] wide;

    assign wide = `MUL128(
        (`READ_U64(buffer, offset)     ^ (`READ_U64(secret, s_offset)     + seed)),
        (`READ_U64(buffer, offset + 8) ^ (`READ_U64(secret, s_offset + 8) - seed))
    );

    always @(posedge clk) begin
        if (rst) begin
            done        <= 0;

            state       <= STATE_IDLE;

            round       <= 0;
            chunk       <= 0;
            offset      <= 0;
            s_offset    <= 0;
            acc         <= 0;
            acc_end     <= 0;
        end else begin
            done        <= (next_state == STATE_DONE);
            state       <= next_state;

            case (state)
                STATE_IDLE: begin end

                STATE_INIT_A: begin
                    // we iterate in reverse because all the iterations only
                    // perform addition which is a commutative operation.
                    // this saves us some mathematical headaches and avoids
                    // extra variables.
                    round       <= 7;
                    chunk       <= (length >> 4) - 1;

                    acc         <= length * 64'h9E3779B185EBCA87;

                    // can't initialize `acc_end` in the same state as we cannot
                    // chain slicing so we reuse the same `wide` wire mechanism
                    // to calculate `mulResult` and then mix it in a separate
                    // init step.
                    offset      <= length - 16;
                    s_offset    <= 119;
                end

                STATE_INIT_B: begin
                    acc_end     <= `MIXLOHI(wide);
                    offset      <= 0;
                    s_offset    <= 0;
                end

                STATE_ROUND_PREP: begin
                    offset      <= round * 16;
                    s_offset    <= round * 16;
                end

                STATE_ROUND_RUN: begin
                    acc <= acc + `MIXLOHI(wide);

                    if (round != 0) round <= round - 1;
                end

                STATE_CHUNK_PREP: begin
                    offset      <= chunk * 16;
                    s_offset    <= (chunk - 8) * 16 + 3;
                end

                STATE_CHUNK_RUN: begin
                    acc_end <= acc_end + `MIXLOHI(wide);

                    if (chunk != 8) chunk <= chunk - 1;
                end

                STATE_DONE: begin end
                default:    begin end
            endcase
        end
    end

    always @(*) begin
        next_state = state;

        case (state)
            STATE_IDLE:         if (start) next_state = STATE_INIT_A;
            STATE_INIT_A:       next_state = STATE_INIT_B;
            STATE_INIT_B:       next_state = STATE_ROUND_PREP;

            STATE_ROUND_PREP:   next_state = STATE_ROUND_RUN;
            STATE_ROUND_RUN:    if (round != 0)     next_state = STATE_ROUND_PREP;
                                else if (chunk < 8) next_state = STATE_DONE;
                                else                next_state = STATE_CHUNK_PREP;

            STATE_CHUNK_PREP:   next_state = STATE_CHUNK_RUN;
            STATE_CHUNK_RUN:    if (chunk != 8) next_state = STATE_CHUNK_PREP;
                                else            next_state = STATE_DONE;

            STATE_DONE:         next_state = STATE_IDLE;
            default:            next_state = STATE_IDLE;
        endcase
    end

    avalanche av_h129to240_intermediate(
        .mode(`AVALANCHE_H3),
        .x0(acc),
        .x1(av_intermediate)
    );

    avalanche av_h129to240(
        .mode(`AVALANCHE_H3),
        .x0(av_intermediate + acc_end),
        .x1(hash)
    );
endmodule
