//======================================
// 1. PROGRAM COUNTER
//======================================

module rv_pc(
    input logic clk, reset, hold,
    input logic [31:0] next_pc,
    output logic [31:0] pc
);

    always_ff @(posedge clk) begin
        if (reset)
            pc <= 32'd0;
        else if (!hold)
            pc <= next_pc;
    end

endmodule


//======================================
// 2. REGISTER FILE
//======================================

module rv_regfile(
    input logic clk, reset, we,
    input logic [4:0] rs1, rs2, rd,
    input logic [31:0] wdata,
    output logic [31:0] rdata1, rdata2
);

    logic [31:0] regs [0:31];

    integer i;

    assign rdata1 = (rs1 == 0) ?
                    32'd0 : regs[rs1];

    assign rdata2 = (rs2 == 0) ?
                    32'd0 : regs[rs2];

    always_ff @(posedge clk) begin

        if (reset) begin
            for (i=0; i<32; i=i+1)
                regs[i] <= 32'd0;
        end

        else if (we && rd != 0)
            regs[rd] <= wdata;

    end

endmodule


//======================================
// 3. ARITHMETIC LOGIC UNIT
//======================================

module rv_alu(
    input logic [31:0] a, b,
    input logic [2:0] op,
    output logic [31:0] y,
    output logic zero
);

    always @* begin

        case (op)

            3'd0: y = a + b;
            3'd1: y = a - b;
            3'd2: y = a & b;
            3'd3: y = a | b;
            3'd4: y = a ^ b;

            default: y = 32'd0;

        endcase

    end

    assign zero = (y == 32'd0);

endmodule


//======================================
// 4. CONTROL UNIT
//======================================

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

            // R-type
            7'b0110011: begin

                case ({instr[31:25],
                       instr[14:12]})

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
                if (instr[14:12] == 3'b000)
                begin
                    reg_write = 1;
                    alu_src = 1;
                    illegal = 0;
                end

            // LW
            7'b0000011:
                if (instr[14:12] == 3'b010)
                begin
                    reg_write = 1;
                    alu_src = 1;
                    mem_read = 1;
                    illegal = 0;
                end

            // SW
            7'b0100011:
                if (instr[14:12] == 3'b010)
                begin
                    alu_src = 1;
                    mem_write = 1;
                    illegal = 0;
                end

            // BEQ
            7'b1100011:
                if (instr[14:12] == 3'b000)
                begin
                    branch = 1;
                    alu_op = 1;
                    illegal = 0;
                end

            default: illegal = 1;

        endcase

    end

endmodule


//======================================
// 5. IMMEDIATE GENERATOR
//======================================

module rv_imm(
    input logic [31:0] instr,
    output logic [31:0] imm
);

    always @* begin

        case (instr[6:0])

            // I-type
            7'b0010011, 7'b0000011:
                imm = {{20{instr[31]}},
                        instr[31:20]};

            // S-type
            7'b0100011:
                imm = {{20{instr[31]}},
                        instr[31:25],
                        instr[11:7]};

            // B-type
            7'b1100011:
                imm = {{19{instr[31]}},
                        instr[31],
                        instr[7],
                        instr[30:25],
                        instr[11:8],
                        1'b0};

            default: imm = 32'd0;

        endcase

    end

endmodule


//======================================
// 6. INSTRUCTION MEMORY
//======================================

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


//======================================
// 7. DATA MEMORY
//======================================

module rv_dmem(
    input logic clk, reset, we,
    input logic [31:0] addr, wdata,
    output logic [31:0] rdata,
    output logic addr_ok
);

    logic [31:0] mem [0:63];

    integer i;

    assign addr_ok = (addr[31:8] == 0)
                     && (addr[1:0] == 2'b00);

    assign rdata = addr_ok ?
                   mem[addr[7:2]] : 32'd0;

    always_ff @(posedge clk) begin

        if (reset) begin

            for (i=0; i<64; i=i+1)
                mem[i] <= 32'd0;

        end

        else if (we && addr_ok)
            mem[addr[7:2]] <= wdata;

    end

endmodule


//======================================
// 8. COMPLETE PROCESSOR TOP MODULE
//======================================

module rv32_single_cycle(

    input logic clk, reset,

    output logic [31:0] pc, instr, next_pc,
    output logic [31:0] alu_result, wb_data,
    output logic [4:0] rd,

    output logic wb_we, mem_re, mem_we,

    output logic [31:0] store_data, load_data,

    output logic taken, fault

);

    logic [4:0] rs1, rs2;

    logic [31:0] a, b, imm;
    logic [31:0] alu_b, target_pc;

    logic [2:0] alu_op;

    logic reg_write, alu_src;
    logic mem_read, mem_write;
    logic branch, zero, illegal, addr_ok;

    // Extract register addresses

    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];
    assign rd  = instr[11:7];

    // Program counter

    rv_pc pc_reg(
        clk, reset, fault, next_pc, pc
    );

    // Instruction memory

    rv_imem imem(pc, instr);

    // Control unit

    rv_decode dec(
        instr, reg_write, alu_src,
        mem_read, mem_write,
        branch, illegal, alu_op
    );

    // Immediate generator

    rv_imm ig(instr, imm);

    // Register file

    rv_regfile rf(
        clk, reset, wb_we,
        rs1, rs2, rd,
        wb_data, a, b
    );

    // ALU operand multiplexer

    assign alu_b = alu_src ? imm : b;

    // ALU

    rv_alu alu(
        a, alu_b, alu_op,
        alu_result, zero
    );

    // Data memory

    assign store_data = b;

    rv_dmem dm(
        clk, reset, mem_we,
        alu_result, store_data,
        load_data, addr_ok
    );

    // Write-back multiplexer

    assign wb_data = mem_read ?
                     load_data : alu_result;

    // Branch and next-PC logic

    assign taken = branch && zero;

    assign target_pc = pc + imm;

    assign next_pc = taken ?
                     target_pc : pc + 32'd4;

    // Fault detection

    assign fault = illegal
        || (pc[1:0] != 2'b00)
        || ((mem_read || mem_write) && !addr_ok)
        || (taken && (target_pc[1:0] != 2'b00));

    // Gated write and memory controls

    assign wb_we = !reset && !fault
                   && reg_write && (rd != 0);

    assign mem_re = !reset && !fault
                    && mem_read;

    assign mem_we = !reset && !fault
                    && mem_write;

endmodule
