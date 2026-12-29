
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
