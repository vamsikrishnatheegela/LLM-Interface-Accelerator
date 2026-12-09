# RTL-to-GDS / tapeout checklist

This is a staged roadmap, not a claim of tapeout completion. No foundry PDK or signoff decks are included.

1. Select a supported, legally usable PDK/platform and confirm standard cells, SRAM macro strategy, metal stack, voltage, and design rules.
2. Elaborate and lint all RTL configurations; resolve width, signedness, latch, reset, and protocol issues.
3. Run directed and constrained-random simulation and reference-model comparisons.
4. Synthesize against selected libraries with real SDC constraints; record tool versions, commit SHA, library revision, PVT corner, and constraints.
5. Floorplan, power planning, placement, CTS, routing, extraction, and post-route STA.
6. Run qualified DRC, LVS, antenna, density, connectivity, and EM/IR checks as applicable.
7. Review waivers and export/validate final GDS.

GDS export alone is not tapeout readiness. Current status is M0 MAC RTL + directed test + generic synthesis only; no PDK-specific PPA, physical implementation, DRC/LVS, or GDS has been generated.