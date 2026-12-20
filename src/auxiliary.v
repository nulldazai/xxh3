`include "src/utils.vh"

module avalanche(
    input   wire [7:0]  mode,
    input   wire [63:0] x0,
    output  reg  [63:0] x1
);
    localparam  MODE_H3     = 2'b00,
                MODE_H64    = 2'b01,
                MODE_RRMXMX = 2'b10;

    always @(*) begin
        case (mode[7:6])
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
    localparam default_secret = {
        8'hb8, 8'hfe, 8'h6c, 8'h39, 8'h23, 8'ha4, 8'h4b, 8'hbe,
        8'h7c, 8'h01, 8'h81, 8'h2c, 8'hf7, 8'h21, 8'had, 8'h1c,
        8'hde, 8'hd4, 8'h6d, 8'he9, 8'h83, 8'h90, 8'h97, 8'hdb,
        8'h72, 8'h40, 8'ha4, 8'ha4, 8'hb7, 8'hb3, 8'h67, 8'h1f,
        8'hcb, 8'h79, 8'he6, 8'h4e, 8'hcc, 8'hc0, 8'he5, 8'h78,
        8'h82, 8'h5a, 8'hd0, 8'h7d, 8'hcc, 8'hff, 8'h72, 8'h21,
        8'hb8, 8'h08, 8'h46, 8'h74, 8'hf7, 8'h43, 8'h24, 8'h8e,
        8'he0, 8'h35, 8'h90, 8'he6, 8'h81, 8'h3a, 8'h26, 8'h4c,
        8'h3c, 8'h28, 8'h52, 8'hbb, 8'h91, 8'hc3, 8'h00, 8'hcb,
        8'h88, 8'hd0, 8'h65, 8'h8b, 8'h1b, 8'h53, 8'h2e, 8'ha3,
        8'h71, 8'h64, 8'h48, 8'h97, 8'ha2, 8'h0d, 8'hf9, 8'h4e,
        8'h38, 8'h19, 8'hef, 8'h46, 8'ha9, 8'hde, 8'hac, 8'hd8,
        8'ha8, 8'hfa, 8'h76, 8'h3f, 8'he3, 8'h9c, 8'h34, 8'h3f,
        8'hf9, 8'hdc, 8'hbb, 8'hc7, 8'hc7, 8'h0b, 8'h4f, 8'h1d,
        8'h8a, 8'h51, 8'he0, 8'h4b, 8'hcd, 8'hb4, 8'h59, 8'h31,
        8'hc8, 8'h9f, 8'h7e, 8'hc9, 8'hd9, 8'h78, 8'h73, 8'h64,
        8'hea, 8'hc5, 8'hac, 8'h83, 8'h34, 8'hd3, 8'heb, 8'hc3,
        8'hc5, 8'h81, 8'ha0, 8'hff, 8'hfa, 8'h13, 8'h63, 8'heb,
        8'h17, 8'h0d, 8'hdd, 8'h51, 8'hb7, 8'hf0, 8'hda, 8'h49,
        8'hd3, 8'h16, 8'h55, 8'h26, 8'h29, 8'hd4, 8'h68, 8'h9e,
        8'h2b, 8'h16, 8'hbe, 8'h58, 8'h7d, 8'h47, 8'ha1, 8'hfc,
        8'h8f, 8'hf8, 8'hb8, 8'hd1, 8'h7a, 8'hd0, 8'h31, 8'hce,
        8'h45, 8'hcb, 8'h3a, 8'h8f, 8'h95, 8'h16, 8'h04, 8'h28,
        8'haf, 8'hd7, 8'hfb, 8'hca, 8'hbb, 8'h4b, 8'h40, 8'h7e
    };

    integer i;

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
