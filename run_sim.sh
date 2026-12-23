#!/usr/bin/env bash
set -euo pipefail
iverilog -g2012 -Wall -o dma_sim DMA_Controller.v AXI_Full_Slave.v AXI_Interconnect.v tb_dma_controller.v
vvp dma_sim
echo "Simulation completed. Open dma_waveform.vcd with GTKWave if desired."
