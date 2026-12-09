# Toolchain

Baseline Ubuntu: git, make, Python 3, Icarus Verilog, Yosys. Future tools: Verilator, Cocotb, NumPy, OpenROAD, OpenLane 2, KLayout, Magic, as supported by selected platform.

Install baseline:
```bash
sudo apt update
sudo apt install -y git make python3 python3-pip python3-venv iverilog yosys
python3 -m venv .venv
source .venv/bin/activate
python -m pip install numpy cocotb
```

Record tool versions, commit SHA, PDK/library revision, PVT corner, clock period/uncertainty, I/O delays, loads, and whether reports are pre-layout, post-placement, post-CTS, or post-route. Generic Yosys statistics are not foundry PPA.
