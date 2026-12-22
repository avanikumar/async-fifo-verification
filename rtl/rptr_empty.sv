module rptr_empty #(parameter A = 4) (
    input              rclk, rrst_n, rinc,
    input  [A:0]       rq2_wptr,
    output reg         rempty,
    output [A-1:0]     raddr,
    output reg [A:0]   rptr
);
    reg  [A:0] rbin;
    wire [A:0] rbin_next  = rbin + (rinc & ~rempty);
    wire [A:0] rgray_next = (rbin_next >> 1) ^ rbin_next;

    always @(posedge rclk or negedge rrst_n)
        if (!rrst_n) {rbin, rptr} <= 0;
        else         {rbin, rptr} <= {rbin_next, rgray_next};

    assign raddr = rbin[A-1:0];

    wire rempty_val = (rgray_next == rq2_wptr);
    always @(posedge rclk or negedge rrst_n)
        if (!rrst_n) rempty <= 1'b1;
        else         rempty <= rempty_val;
endmodule