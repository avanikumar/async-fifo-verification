#!/bin/bash
# Run the testbench against deliberately broken copies of the design
cd "$(dirname "$0")/.."

run_bug () {   # $1=id  $2=description  $3=file  $4=sed expression
    d=sim/bug_$1
    rm -rf $d; mkdir -p $d; cp rtl/*.sv $d/
    sed -i "$4" $d/$3
    if cmp -s rtl/$3 $d/$3; then echo "Bug $1: sed did not change the file"; return; fi
    iverilog -g2012 -o $d/sim.vvp $d/*.sv tb/tb_async_fifo.sv 2> $d/compile.log || { echo "Bug $1: compile error"; return; }
    vvp $d/sim.vvp > $d/out.log
    if grep -q "ALL TESTS PASSED" $d/out.log; then r="MISSED"; else r="DETECTED"; fi
    echo "Bug $1 | $2 | $r"
}

run_bug 1 "Full flag never asserts"        wptr_full.sv  's/wfull <= wfull_val;/wfull <= 0;/'
run_bug 2 "Empty flag never asserts"       rptr_empty.sv 's/rempty <= rempty_val;/rempty <= 0;/'
run_bug 3 "Write address loses top bit"    wptr_full.sv  's/wbin\[A-1:0\];/wbin[A-2:0];/'
run_bug 4 "Read allowed when empty"        rptr_empty.sv 's/(rinc & ~rempty)/(rinc)/'
run_bug 5 "Write pointer ignores full"     wptr_full.sv  's/(winc & ~wfull)/(winc)/'
run_bug 6 "Single-flop synchronizer"       sync_2ff.sv   's/q <= m;/q <= d;/'