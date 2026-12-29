module rv_dmem(

    input logic clk, reset, we,
    input logic [31:0] addr, wdata,

    output logic [31:0] rdata,
    output logic addr_ok

);

    logic [31:0] mem [0:63];

    integer i;

    // Address validation
    assign addr_ok = (addr[31:8] == 0)
                     && (addr[1:0] == 2'b00);

    // Asynchronous read
    assign rdata = addr_ok ?
                   mem[addr[7:2]] : 32'd0;

    // Synchronous write and reset
    always_ff @(posedge clk) begin

        if (reset) begin

            for (i=0; i<64; i=i+1)
                mem[i] <= 32'd0;

        end

        else if (we && addr_ok)

            mem[addr[7:2]] <= wdata;

    end

endmodule
