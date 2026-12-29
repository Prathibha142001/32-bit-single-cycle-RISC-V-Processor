module tb;

    logic clk = 0;
    logic reset = 1;

    wire [31:0] pc, instr, next_pc;
    wire [31:0] alu_result, wb_data;
    wire [4:0] rd;

    wire wb_we, mem_re, mem_we;
    wire taken, fault;

    wire [31:0] store_data, load_data;

    integer checks = 0;
    integer i;

    // Instantiate the processor

    rv32_single_cycle dut(
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .instr(instr),
        .next_pc(next_pc),
        .alu_result(alu_result),
        .wb_data(wb_data),
        .rd(rd),
        .wb_we(wb_we),
        .mem_re(mem_re),
        .mem_we(mem_we),
        .store_data(store_data),
        .load_data(load_data),
        .taken(taken),
        .fault(fault)
    );

    // Clock generation: 10 ns period

    always #5 clk = ~clk;

    // Self-checking task

    task automatic step(
        input logic [31:0] p, np,
        input logic [4:0] d,
        input logic [31:0] val,
        input integer cmd,
        input logic [31:0] address, mval
    );

        begin

            #1;

            if (pc !== p)
                $fatal(1, "PC mismatch");

            if (next_pc !== np)
                $fatal(1, "Next PC mismatch");

            if (fault !== 1'b0)
                $fatal(1, "Unexpected fault");

            if (wb_we !== (d != 0))
                $fatal(1, "Write enable mismatch");

            if (d != 0) begin

                if (rd !== d)
                    $fatal(1, "Destination mismatch");

                if (wb_data !== val)
                    $fatal(1, "Write-back mismatch");

            end

            if (mem_re !== (cmd == 1))
                $fatal(1, "Memory read mismatch");

            if (mem_we !== (cmd == 2))
                $fatal(1, "Memory write mismatch");

            if (cmd != 0) begin

                if (alu_result !== address)
                    $fatal(1, "Address mismatch");

            end

            if (cmd == 1) begin

                if (load_data !== mval)
                    $fatal(1, "Load data mismatch");

            end

            if (cmd == 2) begin

                if (store_data !== mval)
                    $fatal(1, "Store data mismatch");

            end

            if (taken !== (np != p + 32'd4))
                $fatal(1, "Branch mismatch");

            // Wait for instruction execution

            @(posedge clk);
            #1;

            if (pc !== np)
                $fatal(1, "PC update failed");

            if (d != 0) begin

                if (dut.rf.regs[d] !== val)
                    $fatal(1, "Register update failed");

            end

            if (cmd == 2) begin

                if (dut.dm.mem[address >> 2] !== mval)
                    $fatal(1, "Memory update failed");

            end

            if (dut.rf.regs[0] !== 32'd0)
                $fatal(1, "x0 mismatch");

            checks = checks + 1;

            $display(
                "PASS: PC=%0d NEXT=%0d RD=%0d DATA=%h",
                p, np, d, val
            );

            @(negedge clk);

        end

    endtask

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        // Initial reset

        repeat (2) @(posedge clk);

        @(negedge clk);
        reset = 0;

        // PC, Next PC, Destination,
        // Expected value, Memory command,
        // Memory address, Memory data

        // ADDI
        step(0,4,1,32'd10,0,0,0);

        // ADDI
        step(4,8,2,32'd3,0,0,0);

        // ADD
        step(8,12,3,32'd13,0,0,0);

        // SUB
        step(12,16,4,32'd7,0,0,0);

        // AND
        step(16,20,5,32'd2,0,0,0);

        // OR
        step(20,24,6,32'd11,0,0,0);

        // XOR
        step(24,28,7,32'd9,0,0,0);

        // Negative immediate
        step(28,32,8,32'hffffffff,0,0,0);

        // Arithmetic wraparound
        step(32,36,9,32'd0,0,0,0);

        // SW
        step(36,40,0,32'd0,2,4,13);

        // LW
        step(40,44,10,32'd13,1,4,13);

        // BEQ taken
        step(44,52,0,32'd0,0,0,0);

        // ADDI
        step(52,56,11,32'd7,0,0,0);

        // BEQ not taken
        step(56,60,0,32'd0,0,0,0);

        // ADDI
        step(60,64,12,32'd42,0,0,0);

        // Attempt to write x0
        step(64,68,0,32'd0,0,0,0);

        // Initialize loop counter
        step(68,72,13,32'd2,0,0,0);

        // Decrement counter
        step(72,76,13,32'd1,0,0,0);

        // Branch not taken
        step(76,80,0,32'd0,0,0,0);

        // Backward branch
        step(80,72,0,32'd0,0,0,0);

        // Decrement counter again
        step(72,76,13,32'd0,0,0,0);

        // Exit loop
        step(76,84,0,32'd0,0,0,0);

        // Check unsupported instruction

        #1;

        if (fault !== 1'b1)
            $fatal(1, "Fault detection failed");

        if (wb_we !== 1'b0)
            $fatal(1, "Register write during fault");

        if (mem_we !== 1'b0)
            $fatal(1, "Memory write during fault");

        if (mem_re !== 1'b0)
            $fatal(1, "Memory read during fault");

        @(posedge clk);
        #1;

        if (pc !== 32'd84)
            $fatal(1, "PC hold failed");

        // Final state verification

        if (dut.rf.regs[11] !== 32'd7)
            $fatal(1, "x11 mismatch");

        if (dut.rf.regs[12] !== 32'd42)
            $fatal(1, "x12 mismatch");

        if (dut.rf.regs[13] !== 32'd0)
            $fatal(1, "x13 mismatch");

        if (dut.dm.mem[1] !== 32'd13)
            $fatal(1, "Memory mismatch");

        // Display final results

        $display("-------------------------");
        $display("FINAL REGISTER VALUES");

        for (i=0; i<32; i=i+1)
            $display("x%0d = %h",
                     i, dut.rf.regs[i]);

        $display("Memory[1] = %0d",
                 dut.dm.mem[1]);

        $display("Final PC = %0d", pc);

        // Final reset verification

        @(negedge clk);
        reset = 1;

        @(posedge clk);
        #1;

        if (pc !== 32'd0)
            $fatal(1, "PC reset failed");

        if (dut.rf.regs[1] !== 32'd0)
            $fatal(1, "Register reset failed");

        if (dut.dm.mem[1] !== 32'd0)
            $fatal(1, "Memory reset failed");

        $display("-------------------------");

        $display(
            "ALL TESTS PASSED: %0d instructions",
            checks
        );

        $finish;

    end

    // Simulation timeout

    initial begin
        #1000;
        $fatal(1, "Simulation timeout");
    end

endmodule
