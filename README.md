\# Async FIFO Verification



A Gray-code asynchronous FIFO (two independent clocks) written in SystemVerilog, with a self-checking testbench, assertions, and injected-bug testing.



\## Status



| Item | Status |

|---|---|

| FIFO RTL | Planned |

| Self-checking testbench with scoreboard | Planned |

| SVA assertions (full, empty, pointers) | Planned |

| Injected-bug testing | Planned |

| CI | Planned |



\## Design notes (planned)

\- Write and read pointers are converted to Gray code before crossing clock domains

\- Two-flop synchronizers on each crossing

\- Full is detected in the write domain, empty in the read domain



\## Verification approach (planned)

\- Scoreboard compares every read value against a queue-based reference model

\- Random write and read clock ratios and random traffic patterns

\- Assertions on overflow, underflow, and Gray-code pointer behaviour

\- Deliberately break the design in several ways and record which bugs the testbench catches



\## Results

To be added after simulations run.



\## How to run

To be added.

