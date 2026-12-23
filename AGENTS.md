# AGENTS.md

rattle-plantuml: PlantUML sequence diagrams -> SVG renderer, 100% Rattle,
zero deps, single `src/main.rt` (Rust dialect). Sister project of
rattle-mermaid. Current version 0.1.0 (not yet released/tagged — JR
verifies and handles release/launch; never tag/release without JR).

## Rules
- Renderer stays 100% Rattle in `src/main.rt`. Shell/Python only for
  tests, benchmarks and doc-image glue.
- Deterministic output: same input, byte-identical SVG. No HashMap
  iteration, timestamps or randomness in output.
- Unsupported diagram types / syntax are rejected loudly with
  `error: line:col: ...`, non-zero exit, no partial output, never panic.
- After rendering changes, regenerate goldens deliberately:
  for f in tests/*.puml examples/*.puml; do ./build/rattle-plantuml "$f"; done
  then review the diff, and re-run tools/make-hero.py.
- Never claim proved builds or benchmark numbers that were not measured.
  v0.1.0: --proved --release exit 0, 0 proof errors, 665,816-byte
  static-pie binary (23 Dec 2026); 72/72 tests; benchmarks 0.63/1.17/
  4.48 ms medians (small/medium/large), plantuml.jar not measured
  (no Java on build machine).

## Build & test
- Toolchain: community rattleup prebuilt, release rattle-3237c1496.
- Build: `bin/rattle-run --build-only -o build/rattle-plantuml src/main.rt`
  (`--release`, `--proved` variants). `RATTLE_RUN` env overrides in tests.
- Test: `./tests/run.sh` (44 golden fixtures + CLI/error/fuzz checks).
- CI: .github/workflows/ci.yml downloads+caches the toolchain, builds,
  tests, --check fixtures, verifies --proved build.

## Layout
- `split_blocks` -> `parse_diagram` (participants/events/groups/notes)
  -> `render` (gap expansion, rows, activation intervals, group frames,
  participant shapes). Creole-lite in `rich_line`. CLI in `main`
  (-tsvg/-o/-pipe/--check; -tpng deferred to v0.2.0).
