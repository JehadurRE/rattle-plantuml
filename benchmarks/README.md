# Benchmarks

Methodology: `generate.py` writes small (2 messages), medium
(8 participants, 60 messages) and large (20 participants, 500 messages)
sequence diagrams. `run.py` times 51 `-pipe` runs per input and reports
the median wall time (process start + parse + render + write) and the
SVG size. If `PLANTUML_JAR` points at a PlantUML jar and `java` is on
PATH, it also benchmarks `java -jar plantuml.jar -tsvg -pipe`
(11 runs); otherwise that column is "not measured" — never estimated.

Measured 23 Dec 2026 on the build machine, `--proved --release` binary
(665,816 bytes):

| Input | rattle-plantuml median | SVG size | plantuml.jar |
|---|---|---|---|
| small | 0.63 ms | 1,782 B | not measured (no Java) |
| medium | 1.17 ms | 25,067 B | not measured |
| large | 4.48 ms | 186,404 B | not measured |

Install footprint for comparison (from JR's 23 Dec 2026 research):
official `plantuml.jar` ~28 MB plus a JVM; native Linux build ~51 MB;
official Docker image ~139 MB. rattle-plantuml: one 0.65 MB static
binary, zero dependencies.
