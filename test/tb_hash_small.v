`timescale 1ns/1ps

`include "src/utils.vh"

module tb_hash_small;
    reg  [63:0]   seed;
    reg  [63:0]   length;
    reg  [127:0]  buffer;
    reg  [1535:0] secret;
    wire [63:0]   hash_0, hash_1, hash_2, hash_3;

    localparam [1535:0] default_secret = `DEFAULT_SECRET;

    hash_empty dut_0(.seed(seed), .secret(secret), .hash(hash_0));
    hash_1to3  dut_1(.seed(seed), .length(length), .buffer(buffer[127 -: 24]), .secret(secret), .hash(hash_1));
    hash_4to8  dut_2(.seed(seed), .length(length), .buffer(buffer[127 -: 64]), .secret(secret), .hash(hash_2));
    hash_9to16 dut_3(.seed(seed), .length(length), .buffer(buffer),            .secret(secret), .hash(hash_3));

    `include "test/tb_common.vh"

    reg [63:0] hash;

    initial begin
        void'($value$plusargs("SEED=%h", seed));
        void'($value$plusargs("LEN=%h",  length));
        void'($value$plusargs("BUF=%h",  buffer));

        secret = default_secret;

        #10;

        if (length > 16) $fatal(1, "Input larger than 16 bytes");
        else if (length > 8) hash = hash_3;
        else if (length > 3) hash = hash_2;
        else if (length > 0) hash = hash_1;
        else                 hash = hash_0;

        write_u64_le(hash);

        $finish(0);
    end
endmodule
