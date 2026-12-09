# INT4/INT8 Systolic Array Optimization Report

## 1. Architecture

- Parameterized N x N systolic array
- Output-stationary dataflow
- Dual-multiplier INT4/INT8 MAC
- Signed INT4 and INT8 arithmetic
- 32-bit accumulation
- Registered valid propagation

## 2. Functional Verification

| Array | INT8 tests | INT4 tests | Result |
|-------|------------|------------|--------|
| 2x2   | 5          | 5          | PASS   |
| 4x4   | 5          | 5          | PASS   |
| 8x8   | 5          | 5          | PASS   |

Total: 30/30 parameterized tests passed.

Reduction lengths tested: K = 1, 2, 4, 8, 16.

Verilator 5.036 lint: PASS.

## 3. Generic Synthesis Comparison

| Array | PEs | Original Cells | Optimized Cells | Reduction |
|-------|-----|----------------|-----------------|-----------|
| 2x2   | 4   | 4677           | 3365            | 28.05%    |
| 4x4   | 16  | 18547          | 14339           | 22.69%    |
| 8x8   | 64  | 74247          | 57415           | 22.67%    |

## 4. 8x8 Flip-Flop Comparison

| Metric | Original | Optimized |
|--------|----------|-----------|
| DFFE   | 2048     | 2048      |
| DFF    | 1607     | 1543      |
| Total  | 3655     | 3591      |

64 fewer flip-flops in the optimized implementation.

## 5. Tools

- Icarus Verilog 11.0
- Verilator 5.036
- Yosys 0.46

## 6. Limitations

The cell counts are generic synthesis results.
They do not represent technology-mapped standard-cell area,
post-placement area, timing, or power.

Technology mapping, timing analysis, and physical-design
evaluation remain future work.
