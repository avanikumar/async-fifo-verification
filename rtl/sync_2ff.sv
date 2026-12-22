module sync_2ff #(parameter W = 5) (
    input              clk, rst_n,
    input  [W-1:0]     d,
    output reg [W-1:0] q
);
    reg [W-1:0] m;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin m <= 0; q <= 0; end
        else        begin m <= d; q <= m; end
endmodule