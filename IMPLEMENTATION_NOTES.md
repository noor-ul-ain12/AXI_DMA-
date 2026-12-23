# Implementation notes and paper evidence checklist

## RTL changes
1. Implemented repeated multiword transfers using a remaining-word counter.
2. Added source/destination address increments of four bytes per 32-bit word.
3. Added independent AW and W acceptance tracking.
4. Added AXI size and INCR burst attributes for single-beat transfers.
5. Added RRESP, BRESP and RLAST checks.
6. Rejects zero-length and unaligned transfer requests.
7. Replaced the old no-storage slave response stub with a simulation memory.
8. Added delayed READY and delayed read/write responses.
9. Replaced the stale APB-style testbench with a matching integrated AXI testbench.
10. Added a destination-memory scoreboard.

## Required before conference submission
- Run simulation using your local Icarus Verilog installation.
- Save the exact compile/run log and waveform.
- Add tests for lengths 1, 2, 4 and 8.
- Add independent AWREADY and WREADY stall scenarios.
- Add read-response and write-response error tests.
- Run Yosys synthesis on the final RTL and save tool/version and resource report.
- Report only measured values. Do not invent area, frequency or power.

## Claims supported only after the provided test passes
- 32-bit single-channel DMA controller.
- Configurable sequential multiword copy using single-beat AXI transactions.
- Independent AW/W handshake tracking.
- Memory-based functional verification and scoreboard.
- Delayed READY and response behavior in the supplied simulation.

Do not claim multi-beat burst support, full AXI4 compliance, descriptor engine,
interrupts, arbitration matrix, ASIC implementation or PPA unless implemented
and separately demonstrated.

## Testbench coverage in this package
- Transfers of 1, 2, 4 and 8 words.
- Delayed READY and response timing in the memory subordinate.
- Destination scoreboard for every copied word.
- Rejection of an unaligned source address.
