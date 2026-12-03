#!/usr/bin/env python3
"""Fail if the IG Publisher's QA report has errors other than the known ones.

Usage: python scripts/check_qa.py [output/qa.txt] [scripts/known-qa-errors.txt]

The publisher exits 0 even when QA has errors (unless run with -no-errors), and an error listed in
ignoreWarnings.txt is still an error (skill: ig-publisher). So this checks qa.txt itself: every ERROR
line must match a pattern in known-qa-errors.txt, where each pattern follows a "# reason" line.
Patterns are substrings, matched case-sensitively. A known error that no longer occurs is reported,
so the list doesn't outlive the problem.
"""
import sys
from pathlib import Path

qa = Path(sys.argv[1] if len(sys.argv) > 1 else "output/qa.txt")
known_file = Path(sys.argv[2] if len(sys.argv) > 2 else "scripts/known-qa-errors.txt")

known = []  # (pattern, reason)
reason = None
for line in known_file.read_text(encoding="utf-8").splitlines():
    if line.startswith("# "):
        reason = line[2:].strip()
    elif line.strip():
        if reason is None:
            sys.exit(f"{known_file}: pattern without a preceding '# reason' line: {line}")
        known.append((line.strip(), reason))

text = qa.read_text(encoding="utf-8", errors="replace")
version = next((l.split(":", 1)[1].strip() for l in text.splitlines() if l.startswith("IG Publisher Version:")), "unknown")
errors = sorted({l.strip() for l in text.splitlines() if l.startswith("ERROR:")})

unexpected, used = [], set()
for e in errors:
    match = next((p for p, _ in known if p in e), None)
    if match is None:
        unexpected.append(e)
    else:
        used.add(match)

print(f"IG Publisher {version}: {len(errors)} distinct error(s) in {qa}, {len(errors) - len(unexpected)} known")
for p, r in known:
    if p not in used:
        print(f"note: known error no longer reported, remove it from {known_file}: {p}")
for e in unexpected:
    print(f"unexpected: {e}")
sys.exit(1 if unexpected else 0)
