
module pc_tb;

logic clk = 0;
logic reset = 1;
logic hold = 0;
logic [31:0] next_pc = 0;
logic [31:0] pc;

rv_pc dut(
.clk(clk),
.reset(reset),
.hold(hold),
.next_pc(next_pc),
.pc(pc)
);

// Clock generation: 10 ns period
always #5 clk = ~clk;

task automatic check(
input [31:0] expected
);
@(posedge clk);
#1;

if (pc !== expected)
$fatal(1, "PC mismatch: Expected=%0d Actual=%0d",
expected, pc);
else
$display("PASS: PC = %0d", pc);
endtask

initial begin

$dumpfile("dump.vcd");
$dumpvars(0, pc_tb);

// Test 1: Reset
check(0);

// Test 2: PC = 4
@(negedge clk);
reset = 0;
next_pc = 4;
check(4);

// Test 3: PC = 8
@(negedge clk);
next_pc = 8;
check(8);

// Test 4: PC = 12
@(negedge clk);
next_pc = 12;
check(12);

// Test 5: Forward branch target
@(negedge clk);
next_pc = 20;
check(20);

// Test 6: Hold operation
@(negedge clk);
hold = 1;
next_pc = 24;
check(20);

// Test 7: Release hold
@(negedge clk);
hold = 0;
check(24);

// Test 8: Backward branch target
@(negedge clk);
next_pc = 8;
check(8);

// Test 9: Reset priority over hold
@(negedge clk);
reset = 1;
hold = 1;
check(0);

$display("PROGRAM COUNTER PASS");
$finish;

end

endmodule
