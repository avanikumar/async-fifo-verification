module fifo_mem #(parameter D = 8, A = 4) (
    input              wclk, wclken, wfull,
    input  [A-1:0]     waddr, raddr,
    input  [D-1:0]     wdata,
    output [D-1:0]     rdata
);
    reg [D-1:0] mem [0:(1<<A)-1];
    assign rdata = mem[raddr];
    always @(posedge wclk)
        if (wclken && !wfull) mem[waddr] <= wdata;
endmodule