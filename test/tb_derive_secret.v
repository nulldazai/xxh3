`timescale 1ns/1ps

module tb_derive_secret;
    reg  [63:0]   seed;
    wire [1535:0] derived_secret;

    derive_secret dut(
        .seed(seed),
        .derived_secret(derived_secret)
    );

    `include "test/tb_tasks.vh"

    task process_seed;
        input [63:0] test_seed;

        integer i;
        
        begin
            seed = test_seed;

            #10;

            write_u64_le(test_seed);

            for (i = 0; i < 192; i += 1) begin
                $write("%c", derived_secret[1535 - (i * 8) -: 8]);
            end
        end
    endtask

    initial begin
        // LEN       (  1 BYTE )
        // SEED      (  8 BYTES) (LE)
        // SECRET    (192 BYTES)

        $write("%c", 8'd4);

        process_seed(64'h0000000000000000);
        process_seed(64'h0000000000000001);
        process_seed(64'h123456789abcdef0);
        process_seed(64'hffffffffffffffff);

        $finish(0);
    end
endmodule
