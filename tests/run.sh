#!/bin/sh
# Build rattle-plantuml, diff every fixture against its golden SVG,
# and run CLI / error / fuzz regression checks.
set -eu
cd "$(dirname "$0")/.."

if [ -n "${RATTLE_RUN:-}" ]; then
    :
elif command -v rattle-run >/dev/null 2>&1; then
    RATTLE_RUN="$(command -v rattle-run)"
elif [ -x /workspace/rattle-toolchain/rattle-x86_64-linux/bin/rattle-run ]; then
    RATTLE_RUN=/workspace/rattle-toolchain/rattle-x86_64-linux/bin/rattle-run
elif [ -x "$HOME/workspace/rattle-toolchain/rattle-x86_64-linux/bin/rattle-run" ]; then
    RATTLE_RUN="$HOME/workspace/rattle-toolchain/rattle-x86_64-linux/bin/rattle-run"
elif [ -x "$HOME/.rattle/bin/rattle-run" ]; then
    RATTLE_RUN="$HOME/.rattle/bin/rattle-run"
else
    echo "error: rattle-run not found; set RATTLE_RUN to its path" >&2
    exit 1
fi

mkdir -p build
"$RATTLE_RUN" --build-only -o build/rattle-plantuml src/main.rt
BIN=./build/rattle-plantuml
fail=0
count=0
ok() { count=$((count+1)); echo "ok   $1"; }
bad() { count=$((count+1)); echo "FAIL $1"; fail=1; }

for puml in tests/*.puml; do
    golden="${puml%.puml}.svg"
    out="$(mktemp /tmp/rp-golden-XXXXXX.svg)"
    if "$BIN" "$puml" -o "$out" && diff -q "$golden" "$out" >/dev/null; then
        ok "$puml"
    else
        bad "$puml (diff against $golden)"
        diff -u "$golden" "$out" | head -30 || true
    fi
    rm -f "$out"
done

# CLI smoke
printf '@startuml\nAlice -> Bob: hi\n@enduml\n' | "$BIN" -pipe | grep -q '<svg' && ok "stdin -pipe" || bad "stdin -pipe"
"$BIN" --help | grep -q 'USAGE' && ok "--help" || bad "--help"
"$BIN" --version | grep -q '0.1.0' && ok "--version" || bad "--version"
"$BIN" --check tests/auth-flow.puml && ok "--check valid" || bad "--check valid"
if printf '@startuml\nclass Foo\n@enduml\n' | "$BIN" --check - 2>/tmp/rp-err.txt; then
    bad "--check invalid accepted"
elif grep -q 'unsupported diagram type: class' /tmp/rp-err.txt; then
    ok "--check invalid rejected with line:col"
else
    bad "--check invalid message unclear"
fi

# unsupported diagram types are rejected loudly, non-zero, no partial SVG
for kind in mindmap gantt wbs salt json yaml; do
    if printf '@start%s\nfoo\n@end%s\n' "$kind" "$kind" | "$BIN" -pipe >/tmp/rp-out.txt 2>/tmp/rp-err.txt; then
        bad "@start$kind accepted"
    elif grep -q "unsupported diagram type: $kind" /tmp/rp-err.txt && [ ! -s /tmp/rp-out.txt ]; then
        ok "@start$kind rejected"
    else
        bad "@start$kind rejection unclear"
    fi
done
for kw in 'class Foo' 'usecase UC' 'component C' 'state S'; do
    if printf '@startuml\n%s\n@enduml\n' "$kw" | "$BIN" -pipe >/dev/null 2>/tmp/rp-err.txt; then
        bad "'$kw' accepted"
    elif grep -q 'unsupported diagram type' /tmp/rp-err.txt; then
        ok "'$kw' rejected"
    else
        bad "'$kw' rejection unclear"
    fi
done

# syntax errors: line:col, non-zero, never a panic
if printf '@startuml\nAlice -> Bob: hi\nbogus line here\n@enduml\n' | "$BIN" -pipe >/dev/null 2>/tmp/rp-err.txt; then
    bad "bogus line accepted"
elif grep -q 'error: 3:1:' /tmp/rp-err.txt; then
    ok "bogus line line:col error"
else
    bad "bogus line error unclear: $(cat /tmp/rp-err.txt)"
fi
if printf '@startuml\nalt x\nAlice -> Bob: hi\n@enduml\n' | "$BIN" -pipe >/dev/null 2>/tmp/rp-err.txt; then
    bad "unclosed alt accepted"
elif grep -q 'unclosed group' /tmp/rp-err.txt; then
    ok "unclosed alt rejected"
else
    bad "unclosed alt message unclear"
fi
if printf '@startuml\n!include other.puml\n@enduml\n' | "$BIN" -pipe >/dev/null 2>/tmp/rp-err.txt; then
    bad "!include accepted"
elif grep -q 'unsupported: !include' /tmp/rp-err.txt; then
    ok "!include rejected clearly"
else
    bad "!include message unclear"
fi
if printf '@startuml\nAlice -> Bob: hi\n@enduml\n' | "$BIN" -tpng -pipe >/dev/null 2>/tmp/rp-err.txt; then
    bad "-tpng accepted in v0.1.0"
elif grep -q 'not in v0.1.0' /tmp/rp-err.txt; then
    ok "-tpng clearly deferred to v0.2.0"
else
    bad "-tpng message unclear"
fi

# determinism: same input, byte-identical output
"$BIN" tests/auth-flow.puml -o /tmp/rp-a.svg
"$BIN" tests/auth-flow.puml -o /tmp/rp-b.svg
cmp -s /tmp/rp-a.svg /tmp/rp-b.svg && ok "deterministic output" || bad "deterministic output"

# content assertions
grep -q 'ব্যবহারকারী' tests/bengali.svg && ok "Bengali labels intact" || bad "Bengali labels"
grep -q 'font-weight="bold"' tests/creole.svg && ok "creole bold" || bad "creole bold"
grep -q 'plantuml.com' tests/creole.svg && ok "creole link" || bad "creole link"
grep -q '1. request\|>1\. ' tests/autonumber.svg && ok "autonumber" || bad "autonumber"
grep -q '#c0392b' tests/create-destroy.svg && ok "destroy X" || bad "destroy X"

# multiple diagrams in one file -> numbered + named outputs
tmpd="$(mktemp -d)"
printf '@startuml first\nAlice -> Bob: one\n@enduml\n@startuml second\nCarol -> Dave: two\n@enduml\n' > "$tmpd/multi.puml"
"$BIN" -o "$tmpd/out" "$tmpd/multi.puml"
[ -f "$tmpd/out/first.svg" ] && [ -f "$tmpd/out/second.svg" ] && ok "named multi-diagram outputs" || bad "named multi-diagram outputs"
printf '@startuml\nAlice -> Bob: one\n@enduml\n@startuml\nCarol -> Dave: two\n@enduml\n' > "$tmpd/anon.puml"
"$BIN" -o "$tmpd/out2" "$tmpd/anon.puml"
[ -f "$tmpd/out2/anon_001.svg" ] && [ -f "$tmpd/out2/anon_002.svg" ] && ok "numbered multi-diagram outputs" || bad "numbered multi-diagram outputs"
rm -rf "$tmpd"

# fuzz: random / malformed bytes must never panic (exit 0 or clean error)
python3 - <<'PYEOF'
import os, random, subprocess, sys
random.seed(20261223)
bin_ = "./build/rattle-plantuml"
for trial in range(60):
    n = random.randint(0, 4000)
    data = bytes(random.randint(0, 255) for _ in range(n))
    if trial % 3 == 0:
        data = b"@startuml\n" + data + b"\n@enduml\n"
    p = subprocess.run([bin_, "-pipe"], input=data, capture_output=True, timeout=20)
    if p.returncode not in (0, 1, 2) or b"panic" in p.stderr.lower():
        print(f"FAIL fuzz trial {trial}: exit {p.returncode} {p.stderr[:200]!r}")
        sys.exit(1)
print("ok   fuzz 60 malformed inputs, no panics")
PYEOF
count=$((count+1))

echo "----"
if [ "$fail" = 0 ]; then
    echo "all $count tests passed"
else
    echo "FAILURES present ($count checks)"
    exit 1
fi
