# Changelog

## 0.1.0 — 2026-12-23

First release: PlantUML sequence diagrams to SVG in 100% Rattle.

- All 8 participant kinds with aliases, colors, ordering and boxes.
- Full message arrow set (solid/dashed, open/filled/cross/circle heads
  and tails, colored arrows, self, found/lost, `return`).
- Activation (`activate`/`deactivate`, `++`/`--`/`**`/`!!`, nesting),
  `create` / `destroy`.
- Grouping frames: alt/opt/loop/par/break/critical/group, nested, else.
- Notes (left/right/over, multi-line), `ref`, separators, delays,
  autonumber, title/header/footer/caption, `hide footbox`.
- `skinparam` basics + `!theme` palettes, creole-lite inline markup,
  Unicode/Bengali labels.
- CLI: `-tsvg`, `-o <outdir>`, `-pipe`, `--check`, multiple diagrams
  per file. `-tpng` deferred to v0.2.0.
- 44 golden fixtures, 72 tests incl. fuzz; `--proved` build with
  0 proof errors (665,816-byte static binary); sub-millisecond renders.
