`ifndef XXH3_UTILS

    `define XXH3_UTILS

    `define AVALANCHE_H3            { 2'b00, 6'b0 }
    `define AVALANCHE_H64           { 2'b01, 6'b0 }
    `define AVALANCHE_RRMXMX(LEN)   { 2'b10, 2'b0, LEN }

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
`endif
