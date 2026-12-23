---
name: rattle-plantuml
description: Render PlantUML sequence diagrams to SVG with the rattle-plantuml static binary (no Java, Graphviz or Docker). Use when a .puml/.plantuml file or PlantUML sequence source needs an SVG, or when validating sequence diagram syntax in CI.
---

# rattle-plantuml

Zero-dependency PlantUML sequence-diagram renderer (100% Rattle,
~0.65 MB static binary, sub-millisecond renders).

## Use

```sh
rattle-plantuml diagram.puml                 # writes diagram.svg beside it
rattle-plantuml -tsvg -o out/ a.puml b.puml  # output directory
cat diagram.puml | rattle-plantuml -pipe > diagram.svg
rattle-plantuml --check diagram.puml         # validate only, line:col errors
```

## Scope

- Sequence diagrams only: all participant kinds, activation, grouping
  (alt/opt/loop/par/break/critical/group), notes, autonumber, boxes,
  skinparam basics, `!theme`, creole-lite, Bengali/Unicode labels.
- Other diagram types fail loudly:
  `error: line:col: unsupported diagram type: class` (exit non-zero).
- PNG (`-tpng`) is not in v0.1.0; use SVG.
- Output is deterministic (byte-identical for identical input).

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/JehadurRE/rattle-plantuml/main/install.sh | sh
```

Or build from source with the rattleup toolchain:
`bin/rattle-run --proved --release --build-only -o build/rattle-plantuml src/main.rt`
