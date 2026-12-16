"""Render the archived OPC UA manual run as SVG. No network or PLC required."""
from pathlib import Path
import csv

ROOT = Path(__file__).resolve().parent
with (ROOT / "data/SIS3_MATLAB_OPCUA.csv").open(encoding="utf-8-sig") as stream:
    rows = [{k: float(v) for k, v in row.items()} for row in csv.DictReader(stream)]

assert len(rows) == 160
assert all(a["t_s"] < b["t_s"] for a, b in zip(rows, rows[1:]))
assert all(row["SP_bar"] == 2.5 for row in rows)

svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 880 395" width="880" height="395">',
       '<title>Manual run • Pressure, setpoint and drive frequency</title>',
       '<rect width="880" height="395" rx="14" fill="#f5f8fb"/>',
       '<g font-family="Arial, sans-serif" font-size="15" fill="#233a56">']


def label(x, y, value, color="#233a56", weight="normal"):
    svg.append(f'<text x="{x}" y="{y}" fill="{color}" font-weight="{weight}">{value}</text>')


def xpos(t):
    return 65 + 715 * t / rows[-1]["t_s"]


def plot(key, bottom, scale, color, title, dash=""):
    points = " ".join(f'{xpos(row["t_s"]):.2f},{bottom-scale*row[key]:.2f}' for row in rows)
    svg.append(f'<polyline points="{points}" stroke="{color}" fill="none" stroke-width="3" {dash}/>')
    label(790, bottom - scale * rows[-1][key] + 5, title, color, "bold")


for bottom, values, scale, title in [(164, range(4), 36, "Pressure (bar)"),
                                     (330, range(0, 41, 10), 2.7, "Drive frequency (Hz)")]:
    label(27, bottom - 130, title, weight="bold")
    for value in values:
        y = bottom - value * scale
        svg.append(f'<path d="M65 {y}H780" stroke="#cbd9e5"/>')
        label(30, y + 5, value)
    for t in range(0, 51, 10):
        x = xpos(t)
        svg.append(f'<path d="M{x} {bottom}v-108" stroke="#dbe5ec"/>')
        if bottom == 330:
            label(x - 5, 352, t)

plot("SP_bar", 164, 36, "#aa4e18", "SP 2.50", 'stroke-dasharray="8 5"')
plot("PV_bar", 164, 36, "#1262af", "PV 1.53")
plot("Freq_Hz", 330, 2.7, "#067766", "35 Hz")
label(370, 380, "Elapsed time (s)")
svg.append("</g></svg>")
(ROOT / "docs/trace.svg").write_text("\n".join(svg), encoding="utf-8")

