"""Draw the 16 practice cases from output/waveform.vcd as output/waveform.png.

Optional. Needs Python 3.8+ and matplotlib. Run after the simulation:
    python scripts/plot_waveform.py
"""
import re
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT = Path(__file__).resolve().parent.parent / "output"
SIGNALS = ["reset", "enable", "input_a", "input_b", "out"]
CASES, CASE_NS, PS_PER_NS = 16, 10, 1000

ids, changes, now = {}, {s: [] for s in SIGNALS}, 0
for line in (OUT / "waveform.vcd").read_text().splitlines():
    var = re.match(r"\$var \w+ 1 (\S+) (\w+)", line)
    if var:
        ids.setdefault(var.group(1), var.group(2))
    elif re.match(r"#\d+$", line):
        now = int(line[1:]) / PS_PER_NS
    elif re.match(r"[01xz]\S+$", line) and line[1:] in ids:
        changes[ids[line[1:]]].append((now, line[0]))

end = CASES * CASE_NS
fig, axis = plt.subplots(figsize=(12, 5.2), dpi=150)
for row, name in enumerate(reversed(SIGNALS)):
    points = [(t, v) for t, v in changes[name] if t < end]
    levels = {}
    for t, v in points:            # keep the last value at each time
        levels[t] = v
    times = sorted(levels)
    values = [row * 1.5 + int(levels[t]) for t in times]
    color = "#c2410c" if name == "out" else "#1d4ed8"
    axis.step(times + [end], values + values[-1:], where="post", color=color, linewidth=2.2)
    axis.text(-2, row * 1.5 + 0.5, name, ha="right", va="center", fontsize=12, family="monospace")
for case in range(CASES + 1):
    axis.axvline(case * CASE_NS, color="#d4d4d8", linewidth=0.8, zorder=0)
for case in range(CASES):
    axis.text(case * CASE_NS + CASE_NS / 2, 7.35, "T%02d" % (case + 1), ha="center", fontsize=10)
axis.set_xlim(0, end)
axis.set_ylim(-0.3, 7.8)
axis.set_yticks([])
axis.set_xticks(range(0, end + 1, 20))
axis.set_xlabel("Simulation time (ns)")
axis.set_title("digital_controller: Icarus Verilog simulation of the 16 practice cases", pad=12)
for side in ("top", "right", "left"):
    axis.spines[side].set_visible(False)
fig.tight_layout()
fig.savefig(OUT / "waveform.png")
print("wrote output/waveform.png")
