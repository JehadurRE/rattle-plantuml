#!/usr/bin/env python3
"""Compose docs/hero.svg: a collage of rendered examples (light + dark)."""
import pathlib, re
root = pathlib.Path(__file__).parent.parent
panels = [("examples/auth-flow.svg", "Login flow, alt/else, autonumber"),
          ("examples/dark.svg", "Dark theme"),
          ("examples/bengali.svg", "Bengali labels"),
          ("examples/grouping.svg", "Nested alt / group / loop")]
cells = []
for path, cap in panels:
    s = (root/path).read_text()
    m = re.search(r'width="([\d.]+)" height="([\d.]+)"', s)
    w, h = float(m.group(1)), float(m.group(2))
    inner = s[s.index(">")+1:s.rindex("</svg>")]
    cells.append((w, h, inner, cap))
col_w, gap, cap_h, pad = 460, 18, 26, 18
scaled = []
for w, h, inner, cap in cells:
    sc = col_w / w
    scaled.append((col_w, h*sc, sc, inner, cap))
rows = [scaled[:2], scaled[2:]]
row_h = [max(c[1] for c in r) + cap_h for r in rows]
W = pad*2 + col_w*2 + gap
H = pad*2 + sum(row_h) + gap
out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W:.0f}" height="{H:.0f}" viewBox="0 0 {W:.0f} {H:.0f}" font-family="\'Noto Sans\',\'Noto Sans Bengali\',sans-serif">',
       f'<rect width="{W:.0f}" height="{H:.0f}" fill="#f4f6f9"/>']
y = pad
for r, rh in zip(rows, row_h):
    x = pad
    for w, h, sc, inner, cap in r:
        out.append(f'<g transform="translate({x:.0f},{y:.0f}) scale({sc:.4f})">{inner}</g>')
        out.append(f'<text x="{x+col_w/2:.0f}" y="{y+h+18:.0f}" font-size="13" text-anchor="middle" fill="#445">{cap}</text>')
        x += col_w + gap
    y += rh + gap
out.append("</svg>")
(root/"docs/hero.svg").write_text("\n".join(out)+"\n")
print("docs/hero.svg", f"{W:.0f}x{H:.0f}")
