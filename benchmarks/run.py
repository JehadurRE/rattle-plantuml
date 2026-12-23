#!/usr/bin/env python3
"""Benchmark rattle-plantuml: median wall time over repeated -pipe runs.
If a PlantUML jar is available via $PLANTUML_JAR and java is on PATH,
also benchmarks `java -jar plantuml.jar -tsvg -pipe`. Otherwise that
column is reported as not measured (never estimated)."""
import os, pathlib, shutil, statistics, subprocess, time
here = pathlib.Path(__file__).parent
bin_ = here.parent / "build" / "rattle-plantuml-proved"
if not bin_.exists():
    bin_ = here.parent / "build" / "rattle-plantuml"
subprocess.run(["python3", str(here/"generate.py")], check=True)
def bench(cmd, data, runs=51):
    times, out = [], b""
    for _ in range(runs):
        t0 = time.perf_counter()
        p = subprocess.run(cmd, input=data, capture_output=True)
        times.append((time.perf_counter()-t0)*1000)
        out = p.stdout
        assert p.returncode == 0, p.stderr[:300]
    return statistics.median(times), len(out)
jar = os.environ.get("PLANTUML_JAR", "")
have_java = shutil.which("java") and jar and pathlib.Path(jar).exists()
print(f"binary: {bin_} ({bin_.stat().st_size} bytes)")
print(f"{'input':<10} {'rattle-plantuml':>16} {'svg bytes':>10} {'plantuml.jar':>16}")
for name in ["small", "medium", "large"]:
    data = (here/f"{name}.puml").read_bytes()
    ms, n = bench([str(bin_), "-pipe"], data)
    if have_java:
        jms, _ = bench(["java", "-jar", jar, "-tsvg", "-pipe"], data, runs=11)
        j = f"{jms:.1f} ms"
    else:
        j = "not measured"
    print(f"{name:<10} {ms:>13.2f} ms {n:>10} {j:>16}")
