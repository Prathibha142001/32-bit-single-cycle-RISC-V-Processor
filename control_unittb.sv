module control_tb;

logic [31:0] instr;

logic reg_write, alu_src;
logic mem_read, mem_write;
logic branch, illegal;
logic [2:0] alu_op;

rv_decode dut(
.instr(instr),
.reg_write(reg_write),
.alu_src(alu_src),
.mem_read(mem_read),
.mem_write(mem_write),
.branch(branch),
.illegal(illegal),
.alu_op(alu_op)
);

task automatic check(
input string name,
input [31:0] instruction,
input exp_rw,
input exp_as,
input exp_mr,
input exp_mw,
input exp_br,
input exp_il,
input [2:0] exp_op
);

instr = instruction;
#10;
if ({reg_write, alu_src,
     mem_read, mem_write,
     branch, illegal, alu_op}
    !==
    {exp_rw, exp_as,
     exp_mr, exp_mw,
     exp_br, exp_il, exp_op})

$fatal(1,"FAIL: %s",name);

else
$display("PASS: %s",name);

endtask

initial begin

$dumpfile("dump.vcd");
$dumpvars(0,control_tb);

// name, instruction,
// RW, AS, MR, MW, BR, IL, OP

check("ADD",32'h002081b3,
1,0,0,0,0,0,0);

check("SUB",32'h40208233,
1,0,0,0,0,0,1);

check("AND",32'h0020f2b3,
1,0,0,0,0,0,2);

check("OR",32'h0020e333,
1,0,0,0,0,0,3);

check("XOR",32'h0020c3b3,
1,0,0,0,0,0,4);

check("ADDI",32'h00a00093,
1,1,0,0,0,0,0);

check("LW",32'h00402503,
1,1,1,0,0,0,0);

check("SW",32'h00302223,
0,1,0,1,0,0,0);

check("BEQ",32'h00a18463,
0,0,0,0,1,0,1);

// Unsupported opcode
check("INVALID",32'h00000000,
0,0,0,0,0,1,0);

// Unsupported R-type: SLL
check("UNSUPPORTED SLL",32'h002091b3,
0,0,0,0,0,1,0);

// Unsupported branch: BNE
check("UNSUPPORTED BNE",32'h00209463,
0,0,0,0,0,1,0);

$display("CONTROL UNIT PASS");
$finish;

end

endmodule
