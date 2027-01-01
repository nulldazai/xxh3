`define AWAIT(CLK, START, DONE, TIMEOUT, FOR) begin \
    START = 1'b1;                                   \
    @(negedge CLK);                                 \
    START = 1'b0;                                   \
                                                    \
    TIMEOUT = 0;                                    \
                                                    \
    while (!DONE && TIMEOUT < FOR) begin            \
        @(negedge CLK);                             \
                                                    \
        TIMEOUT = TIMEOUT + 1;                      \
    end                                             \
                                                    \
    if (!DONE) $fatal(1, "Timeout");                \
end

task write_u64_le;
    input [63:0] qword;

    integer i;

    begin
        for (i = 0; i < 8; i += 1) begin
            $write("%c", qword[(i * 8) +: 8]);
        end
    end
endtask
