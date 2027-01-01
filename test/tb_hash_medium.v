`timescale 1ns/1ps

`include "src/utils.vh"

module tb_hash_medium;
    reg           clk;
    reg           rst;

    reg           start_0, start_1;

    reg  [63:0]   seed;
    reg  [63:0]   length;
    reg  [1919:0] buffer;
    reg  [1535:0] secret;

    wire          done_0, done_1;
    wire [63:0]   hash_0, hash_1;

    localparam [1535:0] default_secret = `DEFAULT_SECRET;

    hash_17to128 dut_0(
        .clk(clk), .rst(rst),
        .start(start_0),
        .seed(seed), .length(length), .buffer(buffer[1919:896]), .secret(secret),
        .done(done_0), .hash(hash_0)
    );
    hash_129to240 dut_1(
        .clk(clk), .rst(rst),
        .start(start_1),
        .seed(seed), .length(length), .buffer(buffer), .secret(secret),
        .done(done_1), .hash(hash_1)
    );

    `include "test/tb_common.vh"

    reg  [63:0]   hash;

    initial clk = 0;
    always #5 clk = ~clk;

    integer timeout = 0;

    initial begin
        void'($value$plusargs("SEED=%h", seed));
        void'($value$plusargs("LEN=%h",  length));
        void'($value$plusargs("BUF=%h",  buffer));

        secret = default_secret;

        start_0 = 1'b0;
        start_1 = 1'b0;

        // set RESET for 2 clock cycles
        rst = 1'b1;
        repeat (2) @(negedge clk);
        rst = 1'b0;

        if (length > 240)     $fatal(1, "Input larger than 240 bytes");
        else if (length < 17) $fatal(1, "Input smaller than 17 bytes");

        if (length > 128) `AWAIT(clk, start_1, done_1, timeout, 100)
        else              `AWAIT(clk, start_0, done_0, timeout, 100)

        if (length > 128) hash = hash_1;
        else              hash = hash_0;

        write_u64_le(hash);

        $finish(0);
    end
endmodule
