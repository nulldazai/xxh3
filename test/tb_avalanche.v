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

    `include "test/tb_tasks.vh"

    task process_avalanche;
        input [7:0] test_mode;
        input [63:0] test_x0;
        
        begin
            mode = test_mode;
            x0   = test_x0;

            #10;

            $write("%c", test_mode);

            write_u64_le(test_x0);
            write_u64_le(x1);
        end
    endtask

    initial begin
        // LEN          (1 BYTE )
        // MODE ENUM    (1 BYTE )
        // X0           (8 BYTES) (LE)
        // X1           (8 BYTES) (LE)

        $write("%c", 8'd4);

        process_avalanche(`AVALANCHE_H3,           64'h123456789abcdef0);
        process_avalanche(`AVALANCHE_H64,          64'h123456789abcdef0);
        process_avalanche(`AVALANCHE_RRMXMX(4'h4), 64'h123456789abcdef0);
        process_avalanche(`AVALANCHE_RRMXMX(4'h7), 64'h123456789abcdef0);

        $finish(0);
    end
endmodule
