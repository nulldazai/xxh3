task write_u64_le;
    input [64:0] qword;

    integer i;

    begin
        for (i = 0; i < 8; i += 1) begin
            $write("%c", qword[(i * 8) +: 8]);
        end
    end
endtask
