`timescale 1ns/1ps

module tb_hash_small;
    reg  [63:0]   seed;
    reg  [63:0]   length;
    reg  [127:0]  buffer;
    reg  [1535:0] secret;
    wire [63:0]   hash_0, hash_1, hash_2, hash_3;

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
 
    hash_empty dut_0(.seed(seed), .secret(secret), .hash(hash_0));
    hash_1to3  dut_1(.seed(seed), .length(length), .buffer(buffer[127 -: 24]), .secret(secret), .hash(hash_1));
    hash_4to8  dut_2(.seed(seed), .length(length), .buffer(buffer[127 -: 64]), .secret(secret), .hash(hash_2));
    hash_9to16 dut_3(.seed(seed), .length(length), .buffer(buffer),            .secret(secret), .hash(hash_3));

    `include "test/tb_tasks.vh"

    task process_hash;
        input [63:0]  test_seed;
        input [63:0]  test_length;
        input [127:0] test_buffer;

        reg   [63:0] hash;

        integer i;
        
        begin
            seed   = test_seed;
            length = test_length;
            buffer = test_buffer;
            secret = default_secret;

            #10;

            if (test_length > 16) $fatal(1, "Input larger than 16 bytes");
            else if (test_length > 8) hash = hash_3;
            else if (test_length > 3) hash = hash_2;
            else if (test_length > 0) hash = hash_1;
            else                      hash = hash_0;

            write_u64_le(test_seed);
            write_u64_le(test_length);

            for (i = 0; i < 16; i += 1) begin
                $write("%c", test_buffer[127 - (i * 8) -: 8]);
            end

            write_u64_le(hash);
        end
    endtask

    initial begin
        // LEN       ( 1 BYTE )
        // SEED      ( 8 BYTES) (LE)
        // LENGTH    ( 8 BYTES) (LE)
        // BUFFER    (16 BYTES)
        // HASH      ( 8 BYTES) (LE)

        $write("%c", 8'd8);

        process_hash(64'h123456789abcdef0, 64'd0,  128'h00000000000000000000000000000000);
        process_hash(64'hffffffffffffffff, 64'd0,  128'h00000000000000000000000000000000);
        //                                              H I
        process_hash(64'h123456789abcdef0, 64'd2,  128'h48490000000000000000000000000000);
        //                                              H I !
        process_hash(64'hffffffffffffffff, 64'd3,  128'h48492100000000000000000000000000);
        //                                              H E L L O
        process_hash(64'h123456789abcdef0, 64'd5,  128'h48454C4C4F0000000000000000000000);
        //                                              H E L L O   : 3
        process_hash(64'hffffffffffffffff, 64'd8,  128'h48454C4C4F203A330000000000000000);
        //                                              L A B O R A T O R Y
        process_hash(64'h123456789abcdef0, 64'd10, 128'h4C41424F5241544F5259000000000000);
        //                                              L E T   T H E   S U N   R I S E
        process_hash(64'hffffffffffffffff, 64'd16, 128'h4C4554205448452053554E2052495345);

        $finish(0);
    end
endmodule
