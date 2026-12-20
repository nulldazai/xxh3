`include "src/utils.vh"

/*
 * a note on endianness and bit & byte ordering:
 *
 * ```
 * const buf = [_]u8{ 0xAA, 0xBB, 0xCC, 0xDD };
 *
 * std.debug.print("0x{X}\n", .{buf});
 * std.debug.print("0x{X}\n", .{@as(u32, @bitCast(buf))});
 * ```
 *
 * this example produces `0xAABBCCDD` and `0xDDCCBBAA` depending on how the data
 * is interpreted. (ON A LITTLE-ENDIAN MACHINE)
 *
 * when working on this module you must pay mind to the arithmetic operations.
 * xxHash mostly works with little-endian numbers, certain input wires
 * (e.g. seed) accept "integers" from external sources, these are expected to be
 * little-endian, however when mixing these little-endian numbers with longer
 * data slices, the latter's bytes must be reordered.
 *
 * wires are defined as [N:0] where MSB (bit) lives at N and LSB (bit) at N,
 * this is not to be confused with L/MSB (byte).
 * slicing these wires into bytes may/will not lead to any endianness issues,
 * though as demonstrated by the above code sample, a data slice consisting of
 * multiple bytes has different ordering compared to the same slice interpreted
 * as an integer.
 *
 * for any data more than a single byte please inspect the source endianness.
 * if it's from an external source and supposed to be an integer, (e.g. length,
 * seed, etc) it WILL be in little-endian BYTE ordering.
 * if it is a data stream, such as input buffers the BIT ordering may be
 * little-endian the BYTE ordering when interpreted as say u32 or u64 may not be
 * the same, no I'm definite that it WILL NOT be the same.
 */

module main(
    input  wire         clk,
    input  wire         rst
);
    // TODO(nulldazai): implement hashing FSM

    always @(posedge clk) begin
        if (rst) begin
            // ...
        end else begin
            // ...
        end
    end
endmodule
