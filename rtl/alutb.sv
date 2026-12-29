
`timescale 1ns/1ps

module alu_tb;

    logic [31:0] a, b, y;
    logic [2:0] op;
    logic zero;

    rv_alu dut(a,b,op,y,zero);

    task automatic check(
        input [2:0] sel,
        input [31:0] expected
    );
        op = sel;
        #1;

        if (y !== expected ||
            zero !== (expected == 0))
            $fatal(1,"ALU mismatch");
    endtask

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0,alu_tb);

        a = 10;
        b = 3;

        check(0,13);
        check(1,7);
        check(2,2);
        check(3,11);
        check(4,9);

        a = 32'hFFFFFFFF;
        b = 1;
        check(0,0);

        a = 3;
        b = 3;
        check(1,0);

        $display("ALU PASS");
        $finish;

    end
endmodule
