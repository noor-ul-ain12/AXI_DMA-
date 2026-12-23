# Lightweight AXI-Based DMA Controller — Conference Upgrade

## Defined scope
A 32-bit, single-channel DMA copies a configurable number of 32-bit words
between memory locations. Each word uses one single-beat AXI4 INCR transaction:
`AxLEN=0`, `AxSIZE=2` (4 bytes), `AxBURST=INCR`.

This is a moderate RTL design and verification scope. It is **not** a
multi-beat burst engine or a general-purpose, fully featured AXI4 DMA IP.

## Design improvements
- Transfer length is used as a remaining-word counter.
- Source and destination byte addresses increment by four after each completed
  read/write pair.
- AW and W channels are accepted independently; VALID remains asserted until
  the corresponding READY handshake.
- RRESP and BRESP are checked; RLAST is checked for the one-beat read.
- Zero-length and unaligned requests are rejected.
- The simulation memory model stores and returns actual data.
- The testbench scoreboard checks every copied word.
- READY and response delays are included to exercise backpressure.

## Files
- `DMA_Controller.v`: DMA master/controller FSM.
- `AXI_Full_Slave.v`: simulation-only memory subordinate.
- `AXI_Interconnect.v`: one-master/one-subordinate pass-through.
- `tb_dma_controller.v`: integrated testbench and scoreboard.
- `run_sim.sh`: compile and simulation script.
- `IMPLEMENTATION_NOTES.md`: change log and paper-evidence checklist.

The old `AXI_Full_Master.v` response stub is intentionally not included:
the DMA controller itself is the AXI master. The memory model is the
subordinate. This removes a misleading duplicate master block.

## Run
Requires Icarus Verilog:
```bash
chmod +x run_sim.sh
./run_sim.sh
gtkwave dma_waveform.vcd
```

Expected messages:
```text
PASS: 4/4 words copied correctly.
PASS: delayed READY and response handshakes completed.
```

## Memory map used in testbench
256 words × 32 bits (1 KiB). Source byte address is `0x100` (word 64);
destination byte address is `0x200` (word 128); four words are copied.

## Scope and claims
This design exercises the five AXI channels for sequential single-beat
transactions. It does not implement multi-beat bursts, descriptors, interrupts,
multiple channels, multiple outstanding requests, or arbitration. The
interconnect is only a pass-through. Describe it accurately in any paper.
