`timescale 1ns/1ps
// 4-bit combinational ALU.
// Opcode: 00 ADD, 01 SUB, 10 AND, 11 OR.
// All arithmetic wraps to 4 bits. For ADD carry_out is the fifth sum bit.
// For SUB carry_out=1 indicates NO borrow (A >= B).
// For logical operations carry_out and overflow are cleared.
module alu4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire [1:0] op,
    output reg  [3:0] result,
    output reg        carry_out,
    output wire       zero,
    output reg        overflow
);
    reg [4:0] extended;

    always @* begin
        // Defaults prevent unintended latches and stale flags.
        result    = 4'b0000;
        carry_out = 1'b0;
        overflow  = 1'b0;
        extended  = 5'b00000;

        case (op)
            2'b00: begin  // Unsigned add; signed two's-complement overflow flag
                extended  = {1'b0, a} + {1'b0, b};
                result    = extended[3:0];
                carry_out = extended[4];
                overflow  = (~(a[3] ^ b[3])) & (a[3] ^ result[3]);
            end
            2'b01: begin  // Subtract with extended two's-complement addition
                extended  = {1'b0, a} + {1'b0, (~b)} + 5'd1;
                result    = extended[3:0];
                carry_out = extended[4]; // 1 = no borrow
                overflow  = (a[3] ^ b[3]) & (a[3] ^ result[3]);
            end
            2'b10: result = a & b;
            2'b11: result = a | b;
            default: result = 4'b0000;
        endcase
    end

    assign zero = (result == 4'b0000);
endmodule
