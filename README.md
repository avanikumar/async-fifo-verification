# Async FIFO Verification

![Language](https://img.shields.io/badge/language-SystemVerilog-blue)
![Domain](https://img.shields.io/badge/domain-ASIC%20Design%20Verification-informational)
![License](https://img.shields.io/badge/license-MIT-green)
![Status](https://img.shields.io/badge/status-in%20progress-orange)
![CI](https://github.com/avanikumar/async-fifo-verification/actions/workflows/sim.yml/badge.svg)

A Gray-code asynchronous FIFO for safe data transfer between two independent clock domains, together with a self-checking verification environment: scoreboard, randomized stimulus and injected-bug testing. Assertions and functional coverage are planned next.

---

## Table of Contents
1. [Overview](#overview)
2. [Architecture](#architecture)
3. [Verification Plan](#verification-plan)
4. [Bug-Injection Study](#bug-injection-study)
5. [Repository Structure](#repository-structure)
6. [Running the Simulations](#running-the-simulations)
7. [Results](#results)
8. [Roadmap](#roadmap)
9. [References](#references)

---

## Overview

Passing multi-bit values between clock domains is a classic source of silicon bugs. This project implements an asynchronous FIFO that does this safely using Gray-coded pointers and two-flop synchronizers, then builds a verification environment to show that it works and that the environment can detect real faults.

**Goals**
- Design a parameterizable async FIFO (data width, depth)
- Verify it with a self-checking testbench and a reference model
- Prove the testbench is effective by injecting deliberate bugs and measuring how many it catches

---

## Architecture

```mermaid
flowchart LR
    subgraph WR["Write clock domain"]
        W["Write pointer (binary)"] --> WG["Binary to Gray"]
        FULL["Full logic"]
    end
    subgraph MEM["Dual-port memory"]
        M["FIFO memory"]
    end
    subgraph RD["Read clock domain"]
        R["Read pointer (binary)"] --> RG["Binary to Gray"]
        EMPTY["Empty logic"]
    end
    WG -->|"2-flop sync"| EMPTY
    RG -->|"2-flop sync"| FULL
    W --> M
    M --> R
```

**Key design decisions**

| Decision | Reason |
|---|---|
| Gray-coded pointers across domains | Only one bit changes per increment, so a sampled pointer is never badly wrong |
| Two-flop synchronizers | Reduce the chance of metastability reaching downstream logic |
| Full flag in the write domain, empty flag in the read domain | Each flag is computed where it is used, from the synchronized remote pointer |
| Pointers one bit wider than the address | Lets the logic tell a full FIFO from an empty one |

---

## Verification Plan

| Feature | How it is checked | Status |
|---|---|---|
| Data integrity and ordering | Scoreboard compares every read against an array-based reference model | Done |
| Full and empty flags | Directed fill and drain phases (assertions still to come) | Partial |
| Overflow and underflow protection | Scoreboard checks occupancy and reads with no data (assertions still to come) | Partial |
| Gray-code pointer behaviour (one bit changes per step) | Assertions | Planned |
| Different write/read clock ratios | Randomized clock periods (one fixed ratio so far) | Partial |
| Random traffic patterns | Randomized read and write probabilities across four traffic phases | Done |
| Coverage | Functional coverage of fill levels, flag transitions and clock ratios | Planned |

---

## Bug-Injection Study

To measure testbench quality, the design is deliberately broken in several ways and the regression records whether each fault is detected.

| # | Injected bug | Detected? |
|---|---|---|
| 1 | Full flag never asserts | Yes |
| 2 | Empty flag never asserts | Yes |
| 3 | Write address loses top bit | Yes |
| 4 | Read allowed when empty | Yes |
| 5 | Write pointer ignores full | Yes |
| 6 | Single-flop synchronizer | No |

Bug 6 is missed because functional simulation does not model metastability, so a single-flop synchronizer behaves like a correct one. Catching it needs a CDC checking tool or a design-review rule. The regression is run with `bash scripts/run_bugs.sh`.

---

## Repository Structure

```text
async-fifo-verification/
├── rtl/        # FIFO design (async_fifo, fifo_mem, wptr_full, rptr_empty, sync_2ff)
├── tb/         # Self-checking testbench and scoreboard
├── sim/        # Simulation outputs (ignored by git)
├── scripts/    # Bug-injection regression script
├── docs/       # Block diagrams, verification plan, waveforms
├── LICENSE
└── README.md
```

---

## Running the Simulations

Requires Icarus Verilog 12 and GTKWave.

```bash
# Compile and run the testbench
iverilog -g2012 -o sim/async_fifo.vvp rtl/*.sv tb/tb_async_fifo.sv
vvp sim/async_fifo.vvp

# View waveforms
gtkwave sim/async_fifo.vcd

# Run the bug-injection regression
bash scripts/run_bugs.sh
```

---

## Results

- Default testbench run: 288 writes and 288 reads, all read data matched the reference model, and the run ends with `ALL TESTS PASSED`.
- Bug-injection study: 5 of 6 injected faults detected. The one missed fault is explained in the table above.
- Coverage figures and assertion results will be added once those parts are built.

---

## Roadmap

- [x] Repository structure
- [x] Async FIFO RTL with Gray-code pointers
- [x] Self-checking testbench with scoreboard
- [x] Bug-injection study
- [ ] Assertions
- [ ] Randomized clock ratios and traffic
- [ ] Functional coverage
- [x] CI that runs the regression on every push

---

## References

- Clifford E. Cummings, "Simulation and Synthesis Techniques for Asynchronous FIFO Design" (SNUG 2002)
- IEEE 1800, SystemVerilog Language Reference Manual

---

## License

Released under the [MIT License](LICENSE).
