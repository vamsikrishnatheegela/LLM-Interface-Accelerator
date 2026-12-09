# Attention datapath (planned)

Planned blocks: QK tile engine, scale unit, mask handling, exponential approximation, online-softmax state, reciprocal/normalization, and PV accumulator. Carry online-softmax state across K/V tiles; do not store the complete score matrix.
