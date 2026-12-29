module imm_tb;

    logic [31:0] instr;
    logic [31:0] imm;

    rv_imm dut(
        .instr(instr),
        .imm(imm)
    );

    task automatic check(
        input logic [31:0] instruction,
        input logic [31:0] expected
    );
        begin
            instr = instruction;
            #10;

            if (imm !== expected) begin
                $fatal(1, "FAIL: Expected=%h Actual=%h",
                       expected, imm);
            end
            else begin
                $display("PASS: Immediate=%0d",
                         $signed(imm));
            end
        end
    endtask

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, imm_tb);

        // ADDI positive immediate
        check(32'h00a00093, 32'd10);
        check(32'h00300113, 32'd3);

        // ADDI negative immediate
        check(32'hfff00413, 32'hffffffff);

        // LW
        check(32'h00402503, 32'd4);

        // SW positive and negative offsets
        check(32'h00302223, 32'd4);
        check(32'hfe302e23, 32'hfffffffc);

        // BEQ forward and backward offsets
        check(32'h00a18463, 32'd8);
        check(32'hfe000ce3, 32'hfffffff8);

        // Boundary values
        check(32'h7ff00093, 32'd2047);
        check(32'h80000093, 32'hfffff800);

        // R-type and invalid instruction
        check(32'h002081b3, 32'd0);
        check(32'h00000000, 32'd0);

        $display("IMMEDIATE GENERATOR PASS");
        $finish;

    end

endmodule
