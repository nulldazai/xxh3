`include "src/utils.vh"

module avalanche(
    input   wire [7:0]  mode,
    input   wire [63:0] x0,
    output  reg  [63:0] x1
);
    localparam [3:0] MODE_H3     = 4'b0000,
                     MODE_H64    = 4'b0001,
                     MODE_RRMXMX = 4'b0010;

    always @(*) begin
        case (mode[7:4])
            MODE_H3: begin
                x1 = x0 ^ (x0 >> 37);
                x1 = x1 * 64'h165667919E3779F9;
                x1 = x1 ^ (x1 >> 32);
            end

            MODE_H64: begin
                x1 = x0 ^ (x0 >> 33);
                x1 = x1 * 64'hC2B2AE3D27D4EB4F;
                x1 = x1 ^ (x1 >> 29);
                x1 = x1 * 64'h165667B19E3779F9;
                x1 = x1 ^ (x1 >> 32);
            end

            // only used in 4-to-8 code path which means the lower 4 bits can
            // store the maximum possible length (i.e. 8) lowering the mode
            // enum down to a clean 1 byte instead of something like
            // 66 bits (2 for discriminant, 64 for length)
            MODE_RRMXMX: begin
                x1 = x0 ^ ((x0 << 49) | (x0 >> 15)) ^ ((x0 << 24) | (x0 >> 40));
                x1 = x1 * 64'h9FB21C651E98DF25;
                x1 = x1 ^ ((x1 >> 35) + mode[3:0]);
                x1 = x1 * 64'h9FB21C651E98DF25;
                x1 = x1 ^ (x1 >> 28);
            end

            default: x1 = 64'b0;
        endcase
    end
endmodule

module derive_secret(
    input   wire [63:0]   seed,
    output  reg  [1535:0] derived_secret
);
    localparam [1535:0] default_secret = `DEFAULT_SECRET;

    reg [4:0]  i;

    reg [63:0] word0;
    reg [63:0] word1;

    always @(*) begin
        derived_secret = default_secret;

        for (i = 0; i < 12; i += 1) begin
            word0 = `READ_U64(default_secret, i * 16    ) + seed;
            word1 = `READ_U64(default_secret, i * 16 + 8) - seed;

            derived_secret[(1535 - (i * 128)) -: 64] = `BSWAP64(word0);
            derived_secret[(1471 - (i * 128)) -: 64] = `BSWAP64(word1);
        end
    end
endmodule
