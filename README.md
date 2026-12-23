# rattle-plantuml

**PlantUML sequence diagrams without Java, Graphviz or Docker.**

A zero-dependency PlantUML *sequence diagram* renderer written in 100%
[Rattle](https://github.com/anthropics/rattle) — one source file
(`src/main.rt`), compiled to a ~0.65 MB static binary that renders a
diagram in well under a millisecond. Sister project of
[rattle-mermaid](https://github.com/JehadurRE/rattle-mermaid).

![rattle-plantuml examples: login flow with alt/else and autonumber, dark theme, Bengali labels, nested grouping](docs/hero.svg)

## Why

PlantUML is the other dominant diagrams-as-code tool, but rendering one
sequence diagram normally means a ~28 MB `plantuml.jar` plus a JVM
(~51 MB native build, ~139 MB Docker image), and every render pays JVM
startup. Sequence diagrams don't need Graphviz — so this is a clean-room
re-implementation of the PlantUML sequence language (from its public
documentation; no PlantUML source code used) as a single static binary:

| | Official PlantUML | rattle-plantuml |
|---|---|---|
| Install size | ~28 MB jar + JVM (~51 MB native, ~139 MB Docker) | **0.65 MB** static binary |
| Dependencies | Java runtime (Graphviz for other diagram types) | **none** |
| Cold start + render (small) | JVM startup on every run | **0.63 ms** median (measured, see below) |
| Diagram types | all PlantUML types | sequence only (others rejected loudly) |
| Output | SVG, PNG, … | SVG (PNG planned for v0.2.0) |
| Safety | — | `--proved` build: 0 proof errors |

## Install

Prebuilt binary (Linux x86-64, checksum-verified; available with the
v0.1.0 release):

```sh
curl -fsSL https://raw.githubusercontent.com/JehadurRE/rattle-plantuml/main/install.sh | sh
```

That installs `rattle-plantuml` into `~/.local/bin` (override with
`INSTALL_DIR`; pin a tag with `RATTLE_PLANTUML_VERSION=v0.1.0`). Or
download `rattle-plantuml-v0.1.0-x86_64-linux` plus `SHA256SUMS.txt`
from the [releases page](https://github.com/JehadurRE/rattle-plantuml/releases),
verify the checksum, `chmod +x`, and put it on your `PATH`.

From source (needs `rattle-run` from the community rattleup prebuilt
toolchain, release `rattle-3237c1496`, on your `PATH`):

```sh
git clone https://github.com/JehadurRE/rattle-plantuml
cd rattle-plantuml
rattle-run --release --build-only -o build/rattle-plantuml src/main.rt
./build/rattle-plantuml --version
```

Docker (no published image yet — build the binary first, then the
`FROM scratch` image copies it in):

```sh
rattle-run --release --build-only -o rattle-plantuml src/main.rt
docker build -t rattle-plantuml .
docker run --rm -i rattle-plantuml -pipe < diagram.puml > diagram.svg
```

## Quick start

```sh
# render a file (writes diagram.svg beside it)
rattle-plantuml diagram.puml

# PlantUML-style flags
rattle-plantuml -tsvg -o out/ a.puml b.puml
cat diagram.puml | rattle-plantuml -pipe > diagram.svg

# validate only (CI-friendly, line:col diagnostics)
rattle-plantuml --check diagram.puml
```

Input:

```plantuml
@startuml
title Login flow
autonumber
actor User
participant "Web App" as Web
participant "Auth Service" as Auth
database "User DB" as DB
User -> Web: enter credentials
Web -> Auth: validate(token)
activate Auth
Auth -> DB: SELECT user
DB --> Auth: user row
alt credentials valid
    Auth --> Web: session token
    Web --> User: welcome back
else invalid
    Auth --> Web: 401 Unauthorized
    Web --> User: please retry
end
deactivate Auth
@enduml
```

Output: [`examples/auth-flow.svg`](examples/auth-flow.svg) (top-left in the
hero image). More in [`examples/`](examples/): participants, grouping,
notes + autonumber, boxes + activation, dark theme, Bengali labels.

## Gallery

| Participants | Grouping | Notes + autonumber |
|---|---|---|
| ![All 8 participant kinds](examples/participants.svg) | ![Nested alt/group/loop](examples/grouping.svg) | ![Notes and autonumber](examples/notes-autonumber.svg) |

| Boxes + activation | Dark theme | Bengali |
|---|---|---|
| ![Box grouping and activation bars](examples/boxes-activation.svg) | ![Dark theme](examples/dark.svg) | ![Bengali labels](examples/bengali.svg) |

## Supported syntax (v0.1.0)

| Feature | Status |
|---|---|
| Participants: `participant actor boundary control entity database collections queue`, `as` aliases, quoted names, `#color`, `order`, `:Actor:` | ✅ |
| Messages: `-> --> ->> -->> ->x ->o x-> o-> <- <--`, colored `-[#red]>`, dashed `-[dashed]->`, self-messages, found/lost `[ -> A`, `A -> ]`, `return` | ✅ |
| Activation: `activate`/`deactivate`, `++` `--` `**` `!!`, nesting, `create`, `destroy` | ✅ |
| Grouping: `alt`/`else`, `opt`, `loop`, `par`/`else`, `break`, `critical`, `group`, nested | ✅ |
| Notes: `note left/right/over A[, B]`, multi-line `end note`, colors | ✅ |
| `autonumber` (start/increment/stop/resume), `title`, `header`, `footer`, `caption` | ✅ |
| `== separator ==`, `... delay ...`, `ref over`, `box "name" … end box`, `hide footbox` | ✅ |
| `skinparam` basics (background/arrow/participant/note/group colors, font size; unknown keys warn, never fail) | ✅ |
| `!theme` for common themes (plain, cerulean, cyborg/dark, minty, … — palette approximation) | ⚠️ |
| Comments `'` and `/' … '/`, creole-lite (`**bold**`, `//italic//`, `__underline__`, `<color:…>`, `[[url label]]`) | ✅ |
| Unicode labels incl. Bengali (SVG uses Noto Sans / Noto Sans Bengali) | ✅ |
| Multiple `@startuml` blocks per file (named/numbered outputs), `-pipe`, `--check` | ✅ |
| PNG output (`-tpng`) | ❌ v0.2.0 |
| Other diagram types (class, activity, mindmap, …) | ❌ rejected with `error: line:col: unsupported diagram type: …` |
| `!include`, preprocessor macros, sprites, `<img>` | ❌ (`!include` errors clearly) |

## CLI

```
rattle-plantuml [-tsvg] [-o <outdir>] <files...>
rattle-plantuml -pipe [-tsvg] < diagram.puml > diagram.svg
```

- `<files...>` — `.puml` / `.plantuml` / `.pu` (or `-` for stdin).
  Without `-o`, each input writes `<name>.svg` beside it.
- `-o <outdir>` — output directory (created if needed); a value ending
  in `.svg` is the output file (single diagram only).
- `-pipe` — stdin → stdout. `--check` — parse only.
- Errors go to stderr as `error: <file>:<line>:<col>: …`, exit non-zero,
  never a panic, no partial output. Output is deterministic:
  same input, byte-identical SVG.

## Benchmarks (measured)

Median wall time over 51 `-pipe` runs on the build machine
(`benchmarks/run.py`, inputs from `benchmarks/generate.py`):

| Input | rattle-plantuml | SVG size | `java -jar plantuml.jar` |
|---|---|---|---|
| small (2 messages) | **0.63 ms** | 1,782 B | not measured (no Java on the build machine) |
| medium (8 participants, 60 messages) | **1.17 ms** | 25,067 B | not measured |
| large (20 participants, 500 messages) | **4.48 ms** | 186,404 B | not measured |

Binary sizes: default 625,136 B · `--release` 665,808 B ·
`--proved --release` **665,816 B** (static-pie, 0 proof errors).
Set `PLANTUML_JAR` and re-run `benchmarks/run.py` to fill the Java column
on a machine that has it — numbers here are never estimated.

## Build from source

Needs the community rattleup prebuilt toolchain (release
`rattle-3237c1496`, same as rattle-mermaid):

```sh
rattle-run --build-only -o build/rattle-plantuml src/main.rt   # default
rattle-run --release --build-only -o build/rattle-plantuml src/main.rt
rattle-run --proved --release --build-only -o build/rattle-plantuml src/main.rt
./tests/run.sh   # 44 golden fixtures + CLI/error/fuzz checks (72 tests)
```

(`rattle-run` is the toolchain's `bin/rattle-run`; put it on your `PATH`
or set `RATTLE_RUN` for the tests.) Docker is covered under
[Install](#install) above: build the binary first, then
`docker build -t rattle-plantuml .` gives a `FROM scratch` image.

## Honest limits

- Sequence diagrams only, by design. Everything else is a loud error,
  not a wrong picture.
- Layout is PlantUML-*compatible*, not pixel-identical: spacing, theme
  palettes and participant shapes are close approximations.
- Text width is estimated (no font shaping in the binary); very long
  labels get room, but exact metrics come from the SVG viewer's fonts.
- No PNG yet, no `!include`, no sprites/macros. See the table above.

## License

MIT © 2026 Md. Jehadur Rahman Emran. PlantUML is a trademark of its
respective owners; this project is an independent re-implementation of
the sequence-diagram language from public documentation.
