# Verification Plan

M0 tests: reset, signed INT8 products, signed INT4 low-nibble extension, accumulation, clear, one-cycle valid, and Python reference checks.

Future verification matrix:
| Block | Directed | Random/stress |
|---|---|---|
| MAC | extrema, zero, +/-1, clear/reset | thousands of pairs per mode |
| PE | operand flow and stalls | randomized valid gaps |
| Systolic | identity/zero/small matrices | randomized matrices |
| Softmax | equal/dominant scores, masks | wide dynamic range |
| Online attention | single and multiple tiles | random sequence/tile shapes |
| KV cache | write/read/wrap | bank conflicts/boundaries |
| DMA | transfer/backpressure | burst boundaries/stalls |
| AXI | reset/read/write | protocol assertions and random stalls |

Compare against a reference with identical quantization semantics. Report MAE, RMSE, maximum absolute/relative error (with near-zero policy), and cosine similarity. Retain random seeds.
