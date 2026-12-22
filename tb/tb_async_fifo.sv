`timescale 1ns/1ps
module tb_async_fifo;
    parameter DSIZE = 8, ASIZE = 4;
    parameter WHALF = 5, RHALF = 7;       // half-periods: write clock 10ns, read clock 14ns

    reg wclk = 0, rclk = 0, wrst_n = 0, rrst_n = 0;
    reg winc = 0, rinc = 0;
    reg  [DSIZE-1:0] wdata = 0;
    wire [DSIZE-1:0] rdata;
    wire wfull, rempty;
    integer wprob = 50, rprob = 50;       // % chance of writing / reading each cycle

    async_fifo #(DSIZE, ASIZE) dut (.*);

    always #WHALF wclk = ~wclk;
    always #RHALF rclk = ~rclk;

    // Stimulus: drive on the falling edge, DUT samples on the rising edge
    always @(negedge wclk) if (wrst_n) begin
        winc  <= ($urandom % 100) < wprob;
        wdata <= $urandom;
    end
    always @(negedge rclk) if (rrst_n)
        rinc <= ($urandom % 100) < rprob;

    // Scoreboard
    reg [DSIZE-1:0] model [0:65535];
    integer wr_cnt = 0, rd_cnt = 0, errors = 0;

    always @(posedge wclk) if (winc && !wfull) begin
        model[wr_cnt] = wdata;
        wr_cnt = wr_cnt + 1;
        if (wr_cnt - rd_cnt > (1 << ASIZE)) begin
            $display("ERROR: occupancy exceeded depth at %0t", $time);
            errors = errors + 1;
        end
    end

    always @(posedge rclk) if (rinc && !rempty) begin
        if (rd_cnt >= wr_cnt) begin
            $display("ERROR: read with no data written, at %0t", $time);
            errors = errors + 1;
        end else if (rdata !== model[rd_cnt]) begin
            $display("ERROR: read %0d expected %h got %h at %0t",
                     rd_cnt, model[rd_cnt], rdata, $time);
            errors = errors + 1;
        end
        rd_cnt = rd_cnt + 1;
    end

    initial begin
        $dumpfile("sim/async_fifo.vcd");
        $dumpvars(0, tb_async_fifo);
        #50 wrst_n = 1; rrst_n = 1;

        // Phase 1: balanced random traffic
        wprob = 50;  rprob = 50;  repeat (500) @(posedge wclk);
        // Phase 2: fill with no reads, must reach full
        wprob = 100; rprob = 0;   repeat (100) @(posedge wclk);
        if (!wfull) begin $display("ERROR: never became full"); errors = errors + 1; end
        // Phase 3: drain with no writes, must reach empty
        wprob = 0;   rprob = 100; repeat (100) @(posedge rclk);
        if (!rempty) begin $display("ERROR: never became empty"); errors = errors + 1; end
        // Phase 4: fast writer, slow reader
        wprob = 100; rprob = 30;  repeat (300) @(posedge wclk);
        // Final drain
        wprob = 0;   rprob = 100; repeat (100) @(posedge rclk);
        #20;

        if (wr_cnt != rd_cnt) begin
            $display("ERROR: wrote %0d but read %0d", wr_cnt, rd_cnt);
            errors = errors + 1;
        end
        $display("Writes: %0d  Reads: %0d", wr_cnt, rd_cnt);
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule