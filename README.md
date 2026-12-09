# LLM Inference Accelerator

Tapeout-oriented RTL project for a low-precision Transformer attention engine.

**Current status: M0 bring-up.** The initial milestone will implement an INT4/INT8 MAC, directed SystemVerilog simulation, Python reference checks, and generic Yosys synthesis. The systolic array, tiled attention, KV cache, DMA, AXI subsystem, and PDK-specific physical design are subsequent milestones.

## Target architecture
- Parameterized 8x8 systolic array (later 16x16).
- INT4/INT8 baseline, followed by FP8 E4M3/E5M2 and MX-style block scaling.
- Tiled QK / online softmax / PV attention without materializing the complete score matrix.
- Banked KV-cache SRAM model and ping-pong DMA buffers.
- AXI4-Lite control, AXI4 memory-mapped DMA, and AXI4-Stream data.
- Python/NumPy reference models and Cocotb/SystemVerilog verification.
- Yosys and OpenROAD/OpenLane physical-design path, subject to a compatible PDK.

## Planned milestones
1. M0: arithmetic bring-up and regression.
2. M1: processing element and parameterized systolic array.
3. M2: tiled attention and numerically stable online softmax.
4. M3: banked KV cache and double-buffered DMA.
5. M4: CSR and AXI integration.
6. M5: numerical accuracy and constrained-random verification.
7. M6: PDK-specific RTL-to-GDS, timing closure, DRC/LVS, and signoff.

## Tapeout discipline
No TOPS/W, area, timing, or power claims until supported by reproducible runs with tool versions, PDK/library revision, PVT corner, and constraints. GDS export alone is not tapeout readiness: qualified DRC/LVS, extracted timing, antenna/density checks, and signoff review are required. Do not commit proprietary PDK files or licensed libraries.

MIT License.