module hash_empty(
    input   wire [63:0]   seed,
    input   wire [1535:0] secret,
    output  wire [63:0]   hash
);
    reg [63:0] value;

    always @(*) begin
        value = seed ^ `READ_U64(secret, 56) ^ `READ_U64(secret, 64);
    end

    avalanche av_hempty(
        .mode(`AVALANCHE_H64),
        .x0(value),
        .x1(hash)
    );
endmodule

module hash_1to3(
    input   wire [63:0]   seed,
    input   wire [63:0]   length,
    input   wire [23:0]   buffer,
    input   wire [1535:0] secret,
    output  wire [63:0]   hash
);
    reg [31:0] combined;
    reg [63:0] value;

    always @(*) begin
        combined = {                          // [MSB]
            `READ_U8(buffer, (length >> 1)),  // MIDLE-OR-LAST BYTE
            `READ_U8(buffer, 0),              // FIRST BYTE
            length[7:0],                      // LENGTH
            `READ_U8(buffer, (length - 1))    // LAST BYTE
        };                                    // [LSB]

        value = `READ_U32(secret, 0) ^ `READ_U32(secret, 4);
        value = value + seed;
        value = value ^ combined;
    end

    avalanche av_h1to3(
        .mode(`AVALANCHE_H64),
        .x0(value),
        .x1(hash)
    );
endmodule

module hash_4to8(
    input   wire [63:0]   seed,
    input   wire [63:0]   length,
    input   wire [63:0]   buffer,
    input   wire [1535:0] secret,
    output  wire [63:0]   hash
);
    reg [31:0] seed_low;
    reg [63:0] combined;
    reg [63:0] value;

    always @(*) begin
        combined = {
            `READ_U32(buffer, 0),
            `READ_U32(buffer, length - 4)
        };

        seed_low = seed[31:0];

        value = `READ_U64(secret, 8) ^ `READ_U64(secret, 16);
        value = value - (seed ^ (`BSWAP32(seed_low) << 32));
        value = value ^ combined;
    end

    avalanche av_h4to8(
        .mode(`AVALANCHE_RRMXMX(length[3:0])),
        .x0(value),
        .x1(hash)
    );
endmodule

module hash_9to16(
    input   wire [63:0]   seed,
    input   wire [63:0]   length,
    input   wire [127:0]  buffer,
    input   wire [1535:0] secret,
    output  wire [63:0]   hash
);
    reg [63:0] low;
    reg [63:0] high;

    reg [127:0] wide;

    reg [63:0] combined;
    reg [63:0] value;

    always @(*) begin
        low = `READ_U64(secret, 24) ^ `READ_U64(secret, 32);
        low = low + seed;
        low = low ^ `READ_U64(buffer, 0);

        high = `READ_U64(secret, 40) ^ `READ_U64(secret, 48);
        high = high - seed;
        high = high ^ `READ_U64(buffer, length - 8);

        value = length;
        value = value + `BSWAP64(low);
        value = value + high;

        wide = {64'b0, low} * {64'b0, high};

        value = value + (wide[63:0] ^ wide[127:64]);
    end

    avalanche av_h4to8(
        .mode(`AVALANCHE_H3),
        .x0(value),
        .x1(hash)
    );
endmodule
