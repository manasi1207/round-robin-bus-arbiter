# Round Robin Bus Arbiter
A four-requester, synthesizable HDL arbiter that rotates grant priority after each completed transaction. Based on the original REVA University team project report; this repository is a new implementation with an explicit ownership lock so newly arriving requests cannot interrupt an ongoing transaction.

## Block diagram

```mermaid
flowchart LR
  A[Request vector] --> B[Rotating priority scan]
  P[Priority pointer] --> B
  B --> C[Grant / owner lock]
  C --> D[Shared bus master grants]
  D --> E[Done handshake]
  E --> P
  E --> C
```

## Interface
- clk: positive-edge clock
- rst: asynchronous active-high reset, initial priority requester 0
- req[3:0]: request bits; requesting master holds its request until done
- done: asserted for the current granted owner's completion
- grant[3:0]: one-hot grant; zero denotes idle

When idle, the pointer determines the cyclic scan order. At an active clock edge, a grant with done low becomes the locked owner. The pointer advances to the next index only on a completing grant; done during idle is ignored. Under persistent requests and progressing transactions, every requester is served within four completed grants. A stalled master that never asserts done blocks progress; this arbiter does not implement timeouts or preemption.

## Run
```sh
make test
make synth
gtkwave build/arbiter.vcd
```
Or in ModelSim: `do sim.do`. The self-checking testbench compares the RTL against a behavioral owner/pointer model, exercising idle/reset, full and partial contention, ownership stability, completion and 300 randomized cycles. The result demonstrates simulation behavior, not physical FPGA timing.

Spartan-6/FPGA integration: map request sources and grant consumers within the target top-level, set a clock constraint for the actual board, and run vendor synthesis, implementation and timing checks. No board-specific bitstream is provided.

## Interview discussion
Explain fixed versus rotating priority, starvation, one-hot mutual exclusion, transaction locking, pointer wraparound, latency, synchronous sampling, and the fairness assumptions.

See [RESULTS.md](RESULTS.md) for the recorded verification checks.
