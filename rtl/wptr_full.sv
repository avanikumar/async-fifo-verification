module wptr_full #(parameter A = 4) (
    input              wclk, wrst_n, winc,
    input  [A:0]       wq2_rptr,
    output reg         wfull,
    output [A-1:0]     waddr,
    output reg [A:0]   wptr
);
    reg  [A:0] wbin;
    wire [A:0] wbin_next  = wbin + (winc & ~wfull);
    wire [A:0] wgray_next = (wbin_next >> 1) ^ wbin_next;

    always @(posedge wclk or negedge wrst_n)
        if (!wrst_n) {wbin, wptr} <= 0;
        else         {wbin, wptr} <= {wbin_next, wgray_next};

    assign waddr = wbin[A-1:0];

    wire wfull_val = (wgray_next == {~wq2_rptr[A:A-1], wq2_rptr[A-2:0]});
    always @(posedge wclk or negedge wrst_n)
        if (!wrst_n) wfull <= 1'b0;
        else         wfull <= wfull_val;
endmodule