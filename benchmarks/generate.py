#!/usr/bin/env python3
"""Generate small/medium/large sequence diagram benchmark inputs."""
import pathlib
here = pathlib.Path(__file__).parent
small = "@startuml\nAlice -> Bob: hello\nBob --> Alice: hi\n@enduml\n"
med = ["@startuml", "title Medium", "autonumber"]
for i in range(8):
    med.append(f"participant S{i}")
for i in range(60):
    med.append(f"S{i%8} -> S{(i+1)%8}: request {i} with a label")
    if i % 10 == 9:
        med.append("note right: checkpoint")
med.append("@enduml")
large = ["@startuml", "title Large"]
for i in range(20):
    large.append(f"participant P{i}")
for i in range(500):
    large.append(f"P{i%20} -> P{(i+7)%20}: message number {i} carrying some payload text")
    if i % 50 == 49:
        large += ["alt branch", f"P0 -> P1: alt {i}", "else other", "P1 --> P0: other", "end"]
large.append("@enduml")
(here/"small.puml").write_text(small)
(here/"medium.puml").write_text("\n".join(med)+"\n")
(here/"large.puml").write_text("\n".join(large)+"\n")
print("wrote small/medium/large")
