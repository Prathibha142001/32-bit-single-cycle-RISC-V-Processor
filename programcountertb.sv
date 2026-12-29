`timescale 1ns/1ps


module imem_tb;

logic [31:0] addr;
logic [31:0] instr;

rv_imem dut(
.addr(addr),
.instr(instr)
);

task automatic check(
input [31:0] address,
input [31:0] expected
);

addr = address;
#10;

if (instr !== expected)
$fatal(1,
"FAIL: Address=%0d Expected=%h Actual=%h",
addr, expected, instr);
else
$display("PASS: Address=%0d Instruction=%h",
addr, instr);

endtask

initial begin

$dumpfile("dump.vcd");
$dumpvars(0, imem_tb);

check(0,  32'h00a00093);
check(4,  32'h00300113);
check(8,  32'h002081b3);
check(12, 32'h40208233);
check(16, 32'h0020f2b3);
check(20, 32'h0020e333);
check(24, 32'h0020c3b3);
check(28, 32'hfff00413);
check(32, 32'h00140493);
check(36, 32'h00302223);
check(40, 32'h00402503);
check(44, 32'h00a18463);
check(48, 32'h06300593);
check(52, 32'h00700593);
check(56, 32'h00208463);
check(60, 32'h02a00613);
check(64, 32'h07b00013);
check(68, 32'h00200693);
check(72, 32'hfff68693);
check(76, 32'h00068463);
check(80, 32'hfe000ce3);
check(84, 32'h00000000);

// Invalid addresses
check(100, 32'h00000000);
check(2,   32'h00000000);

$display("INSTRUCTION MEMORY PASS");
$finish;

end

endmodule
