
`timescale 1ns/1ps

module rv_decode(
    input logic [31:0] instr,
    output logic reg_write, alu_src,
    output logic mem_read, mem_write,
    output logic branch, illegal,
    output logic [2:0] alu_op
);

    always @* begin

        reg_write = 0;
        alu_src = 0;
        mem_read = 0;
        mem_write = 0;
        branch = 0;
        illegal = 1;
        alu_op = 3'd0;

        case (instr[6:0])

            // R-type instructions
            7'b0110011: begin

                case ({instr[31:25],instr[14:12]})

                    10'b0000000_000: begin
                        alu_op = 0;
                        illegal = 0;
                    end

                    10'b0100000_000: begin
                        alu_op = 1;
                        illegal = 0;
                    end

                    10'b0000000_111: begin
                        alu_op = 2;
                        illegal = 0;
                    end

                    10'b0000000_110: begin
                        alu_op = 3;
                        illegal = 0;
                    end

                    10'b0000000_100: begin
                        alu_op = 4;
                        illegal = 0;
                    end

                    default: illegal = 1;

                endcase

                reg_write = !illegal;

            end

            // ADDI
            7'b0010011:
                if (instr[14:12] == 3'b000) begin
                    reg_write = 1;
                    alu_src = 1;
                    illegal = 0;
                end

            // LW
            7'b0000011:
                if (instr[14:12] == 3'b010) begin
                    reg_write = 1;
                    alu_src = 1;
                    mem_read = 1;
                    illegal = 0;
                end

            // SW
            7'b0100011:
                if (instr[14:12] == 3'b010) begin
                    alu_src = 1;
                    mem_write = 1;
                    illegal = 0;
                end

            // BEQ
            7'b1100011:
                if (instr[14:12] == 3'b000) begin
                    branch = 1;
                    alu_op = 1;
                    illegal = 0;
                end

            default: illegal = 1;

        endcase
    end

endmodule
