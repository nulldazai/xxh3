`ifndef XXH3_UTILS

    `define XXH3_UTILS

    `define DEFAULT_SECRET {                                    \
        8'hb8, 8'hfe, 8'h6c, 8'h39, 8'h23, 8'ha4, 8'h4b, 8'hbe, \
        8'h7c, 8'h01, 8'h81, 8'h2c, 8'hf7, 8'h21, 8'had, 8'h1c, \
        8'hde, 8'hd4, 8'h6d, 8'he9, 8'h83, 8'h90, 8'h97, 8'hdb, \
        8'h72, 8'h40, 8'ha4, 8'ha4, 8'hb7, 8'hb3, 8'h67, 8'h1f, \
        8'hcb, 8'h79, 8'he6, 8'h4e, 8'hcc, 8'hc0, 8'he5, 8'h78, \
        8'h82, 8'h5a, 8'hd0, 8'h7d, 8'hcc, 8'hff, 8'h72, 8'h21, \
        8'hb8, 8'h08, 8'h46, 8'h74, 8'hf7, 8'h43, 8'h24, 8'h8e, \
        8'he0, 8'h35, 8'h90, 8'he6, 8'h81, 8'h3a, 8'h26, 8'h4c, \
        8'h3c, 8'h28, 8'h52, 8'hbb, 8'h91, 8'hc3, 8'h00, 8'hcb, \
        8'h88, 8'hd0, 8'h65, 8'h8b, 8'h1b, 8'h53, 8'h2e, 8'ha3, \
        8'h71, 8'h64, 8'h48, 8'h97, 8'ha2, 8'h0d, 8'hf9, 8'h4e, \
        8'h38, 8'h19, 8'hef, 8'h46, 8'ha9, 8'hde, 8'hac, 8'hd8, \
        8'ha8, 8'hfa, 8'h76, 8'h3f, 8'he3, 8'h9c, 8'h34, 8'h3f, \
        8'hf9, 8'hdc, 8'hbb, 8'hc7, 8'hc7, 8'h0b, 8'h4f, 8'h1d, \
        8'h8a, 8'h51, 8'he0, 8'h4b, 8'hcd, 8'hb4, 8'h59, 8'h31, \
        8'hc8, 8'h9f, 8'h7e, 8'hc9, 8'hd9, 8'h78, 8'h73, 8'h64, \
        8'hea, 8'hc5, 8'hac, 8'h83, 8'h34, 8'hd3, 8'heb, 8'hc3, \
        8'hc5, 8'h81, 8'ha0, 8'hff, 8'hfa, 8'h13, 8'h63, 8'heb, \
        8'h17, 8'h0d, 8'hdd, 8'h51, 8'hb7, 8'hf0, 8'hda, 8'h49, \
        8'hd3, 8'h16, 8'h55, 8'h26, 8'h29, 8'hd4, 8'h68, 8'h9e, \
        8'h2b, 8'h16, 8'hbe, 8'h58, 8'h7d, 8'h47, 8'ha1, 8'hfc, \
        8'h8f, 8'hf8, 8'hb8, 8'hd1, 8'h7a, 8'hd0, 8'h31, 8'hce, \
        8'h45, 8'hcb, 8'h3a, 8'h8f, 8'h95, 8'h16, 8'h04, 8'h28, \
        8'haf, 8'hd7, 8'hfb, 8'hca, 8'hbb, 8'h4b, 8'h40, 8'h7e  \
    }

    `define AVALANCHE_H3            { 4'b00, 4'b0 }
    `define AVALANCHE_H64           { 4'b01, 4'b0 }
    `define AVALANCHE_RRMXMX(LEN)   { 4'b10, LEN }

    `define READ_U8(X, OFF) X[$bits(X) - 1 - (OFF * 8) -: 8]

    `define READ_U32(X, OFF) {  \
        `READ_U8(X, (OFF + 3)), \
        `READ_U8(X, (OFF + 2)), \
        `READ_U8(X, (OFF + 1)), \
        `READ_U8(X, (OFF + 0))  \
    }

    `define READ_U64(X, OFF) {  \
        `READ_U8(X, (OFF + 7)), \
        `READ_U8(X, (OFF + 6)), \
        `READ_U8(X, (OFF + 5)), \
        `READ_U8(X, (OFF + 4)), \
        `READ_U8(X, (OFF + 3)), \
        `READ_U8(X, (OFF + 2)), \
        `READ_U8(X, (OFF + 1)), \
        `READ_U8(X, (OFF + 0))  \
    }

    `define BSWAP32(X) { X[7:0],   X[15:8],  X[23:16], X[31:24] }

    `define BSWAP64(X) { X[7:0],   X[15:8],  X[23:16], X[31:24], \
                         X[39:32], X[47:40], X[55:48], X[63:56] }

    `define MUL128(LO, HI) { 64'b0, LO } * { 64'b0, HI }

    `define MIXLOHI(WIDE) (WIDE[63:0] ^ WIDE[127:64])

`endif
