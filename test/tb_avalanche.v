`timescale 1ns/1ps

module tb_avalanche;
    reg  [7:0]  mode;
    reg  [63:0] x0;
    wire [63:0] x1;

    avalanche dut(
        .mode(mode),
        .x0(x0),
        .x1(x1)
    );

    `include "test/tb_common.vh"

    initial begin
        void'($value$plusargs("MODE=%h", mode));
        void'($value$plusargs("X0=%h",   x0));

        #10;

        write_u64_le(x1);

        $finish(0);
    end
endmodule
