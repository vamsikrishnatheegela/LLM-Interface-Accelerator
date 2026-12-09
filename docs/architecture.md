# Architecture

The accelerator computes tiled attention: O = softmax(QK^T / sqrt(d_k))V. Intended dataflow: load Q/K tiles; compute score tile; update online-softmax state (running max, denominator, weighted-value accumulator); load matching V tile; update weighted-value accumulator; normalize and write output. The full score matrix is never materialized.

## Numeric contract
- INT4: signed two's-complement low nibble.
- INT8: signed two's-complement byte.
- Product sign-extended into 32-bit accumulation.
- Initial accumulator wraps modulo 2^32.
- FP8 requires explicit E4M3/E5M2 variant, NaN/Inf/subnormal, rounding, saturation, and accumulation rules.
- MX-style block scaling requires block size and shared-scale encoding.

Expansion: MAC -> PE -> 2x2 -> 8x8 array -> QK -> online softmax -> PV -> KV cache/DMA -> AXI/top integration.
