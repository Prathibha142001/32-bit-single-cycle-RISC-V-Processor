module dmem_tb;

logic clk = 0;
    logic reset = 1;
    logic we = 0;

logic [31:0] addr = 0;
    logic [31:0] wdata = 0;

logic [31:0] rdata;
    logic addr_ok;

rv_dmem dut(
        .clk(clk),
        .reset(reset),
        .we(we),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .addr_ok(addr_ok)
    );

// Clock period = 10 ns
    always #5 clk = ~clk;

task automatic check(
        input logic [31:0] expected,
        input logic valid
    );
        begin
            #1;

if (rdata !== expected)
                $fatal(1,
                    "Data mismatch: expected=%h actual=%h",
                    expected, rdata);

if (addr_ok !== valid)
                $fatal(1, "Address validation failed");

$display(
                "PASS: addr=%0d rdata=%0d addr_ok=%b",
                addr, rdata, addr_ok);
        end
    endtask

    initial begin

$dumpfile("dump.vcd");
        $dumpvars(0, dmem_tb);

// Test 1: Reset
        @(posedge clk);
        check(32'd0, 1'b1);

// Test 2: Write 13 at address 4
        @(negedge clk);
        reset = 0;
        we = 1;
        addr = 32'd4;
        wdata = 32'd13;

@(posedge clk);
        check(32'd13, 1'b1);

// Test 3: Write 25 at address 8
        @(negedge clk);
        addr = 32'd8;
        wdata = 32'd25;

@(posedge clk);
        check(32'd25, 1'b1);

// Test 4: Read address 4
        @(negedge clk);
        we = 0;
        addr = 32'd4;
        check(32'd13, 1'b1);

// Test 5: Read address 8
        @(negedge clk);
        addr = 32'd8;
        check(32'd25, 1'b1);

// Test 6: Write disabled
        @(negedge clk);
        addr = 32'd4;
        wdata = 32'd99;
        we = 0;

@(posedge clk);
        check(32'd13, 1'b1);

// Test 7: Misaligned address
        @(negedge clk);
        addr = 32'd2;
        wdata = 32'd99;
        we = 1;

@(posedge clk);
        check(32'd0, 1'b0);

// Test 8: Out-of-range address
        @(negedge clk);
        addr = 32'd256;

@(posedge clk);
        check(32'd0, 1'b0);

// Test 9: Check invalid writes
        // did not corrupt address 0
        @(negedge clk);
        we = 0;
        addr = 32'd0;
        check(32'd0, 1'b1);

// Test 10: Last valid address
        @(negedge clk);
        we = 1;
        addr = 32'd252;
        wdata = 32'd100;

@(posedge clk);
        check(32'd100, 1'b1);

// Test 11: Reset memory again
        @(negedge clk);
        reset = 1;
        we = 0;

@(posedge clk);
        check(32'd0, 1'b1);

// Test 12: Verify address 4 cleared
        @(negedge clk);
        reset = 0;
        addr = 32'd4;
        check(32'd0, 1'b1);

        $display("DATA MEMORY PASS");

        $finish;

    end

endmodule
