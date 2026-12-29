
`timescale 1ns/1ps

module rv_imem(
    input logic [31:0] addr,
    output logic [31:0] instr
);

    always @* begin
        case (addr)

            32'd0:  instr = 32'h00a00093;
            32'd4:  instr = 32'h00300113;
            32'd8:  instr = 32'h002081b3;
            32'd12: instr = 32'h40208233;
            32'd16: instr = 32'h0020f2b3;
            32'd20: instr = 32'h0020e333;
            32'd24: instr = 32'h0020c3b3;
            32'd28: instr = 32'hfff00413;
            32'd32: instr = 32'h00140493;
            32'd36: instr = 32'h00302223;
            32'd40: instr = 32'h00402503;
            32'd44: instr = 32'h00a18463;
            32'd48: instr = 32'h06300593;
            32'd52: instr = 32'h00700593;
            32'd56: instr = 32'h00208463;
            32'd60: instr = 32'h02a00613;
            32'd64: instr = 32'h07b00013;
            32'd68: instr = 32'h00200693;
            32'd72: instr = 32'hfff68693;
            32'd76: instr = 32'h00068463;
            32'd80: instr = 32'hfe000ce3;
            32'd84: instr = 32'h00000000;

            default: instr = 32'h00000000;

        endcase
    end

endmodule
