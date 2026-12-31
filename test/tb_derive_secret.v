`timescale 1ns/1ps

module tb_derive_secret;
    reg  [63:0]   seed;
    wire [1535:0] derived_secret;

    derive_secret dut(
        .seed(seed),
        .derived_secret(derived_secret)
    );

    `include "test/tb_common.vh"

    integer i;

    initial begin
        void'($value$plusargs("SEED=%h", seed));

        #10;

        for (i = 0; i < 192; i += 1) begin
            $write("%c", derived_secret[1535 - (i * 8) -: 8]);
        end

        $finish(0);
    end
endmodule
