`timescale 1ns/1ps
module tb_alu4;
    reg  [3:0] a;
    reg  [3:0] b;
    reg  [1:0] op;
    wire [3:0] result;
    wire       carry_out;
    wire       zero;
    wire       overflow;

    reg  [4:0] expected_ext;
    reg  [3:0] expected_result;
    reg        expected_carry;
    reg        expected_zero;
    reg        expected_overflow;
    integer i, j, k, checks;

    alu4 dut (
        .a(a), .b(b), .op(op),
        .result(result), .carry_out(carry_out),
        .zero(zero), .overflow(overflow)
    );

    initial begin
        if ($test$plusargs("VCD")) begin
            $dumpfile("build/alu4.vcd");
            $dumpvars(0, tb_alu4);
        end

        a = 0; b = 0; op = 0; checks = 0;
        // Exhaustive test: 16 A values x 16 B values x 4 opcodes.
        for (k = 0; k < 4; k = k + 1) begin
            for (i = 0; i < 16; i = i + 1) begin
                for (j = 0; j < 16; j = j + 1) begin
                    a = i;
                    b = j;
                    op = k;
                    expected_ext = 5'd0;
                    expected_result = 4'd0;
                    expected_carry = 1'b0;
                    expected_overflow = 1'b0;

                    case (op)
                        2'b00: begin
                            expected_ext = {1'b0, a} + {1'b0, b};
                            expected_result = expected_ext[3:0];
                            expected_carry = expected_ext[4];
                            expected_overflow = ((a[3] == b[3]) &&
                                                 (expected_result[3] != a[3]));
                        end
                        2'b01: begin
                            expected_ext = {1'b0, a} + {1'b0, (~b)} + 5'd1;
                            expected_result = expected_ext[3:0];
                            // Independent unsigned reference for no-borrow flag.
                            expected_carry = (a >= b);
                            expected_overflow = ((a[3] != b[3]) &&
                                                 (expected_result[3] != a[3]));
                        end
                        2'b10: expected_result = a & b;
                        2'b11: expected_result = a | b;
                    endcase
                    expected_zero = (expected_result == 4'd0);

                    #1; // Allow combinational propagation before comparison.
                    if (result !== expected_result ||
                        carry_out !== expected_carry ||
                        zero !== expected_zero ||
                        overflow !== expected_overflow) begin
                        $display("FAIL op=%b a=%h b=%h: got result=%h carry=%b zero=%b ovf=%b; expected result=%h carry=%b zero=%b ovf=%b",
                            op, a, b, result, carry_out, zero, overflow,
                            expected_result, expected_carry, expected_zero, expected_overflow);
                        $fatal(1, "ALU verification failed");
                    end
                    checks = checks + 1;
                end
            end
        end
        $display("PASS alu4: %0d exhaustive vector checks", checks);
        $finish;
    end
endmodule
