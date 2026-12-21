#!/usr/bin/env python3
"""Check that Status Bar accessors only reference declared C struct fields.

This detects missing members without guessing or modifying the private binary ABI.
It is a source consistency check, not an Xcode compilation or iOS layout guarantee.
"""
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parents[1]
path = Path(sys.argv[1]) if len(sys.argv) > 1 else root / "TendiesMaker/Hotd0g/Hotd0gShim.m"
source = path.read_text(encoding="utf-8-sig")
structs = dict((name, body) for body, name in re.findall(
    r"typedef\s+struct\s*\{([^{}]*)\}\s*(HDStatusBar(?:Raw|Override)Data)\s*;", source, re.S))
assert set(structs) == {"HDStatusBarRawData", "HDStatusBarOverrideData"}, "Status Bar layouts not found"
def fields(body):
    return set(re.findall(r"(?:bool|char|unsigned\s+int|int|double|HDStatusBarRawData)\s+(\w+)", body))
raw = fields(structs["HDStatusBarRawData"])
overrides = fields(structs["HDStatusBarOverrideData"])
errors = []
accessors = re.findall(r'HG_(?:NUM|READ)\(@"[^\"]+",\s*(\w+),\s*(\w+)', source)
for flag, field in accessors:
    if flag not in overrides: errors.append("Missing override member: " + flag)
    if field not in raw: errors.append("Missing raw member: " + field)
section = source[source.index("} HDStatusBarOverrideData;"):]
for member in re.findall(r"data(?:\.|->)(\w+)", section):
    if member != "FLAG" and member not in overrides: errors.append("Missing direct override member: " + member)
for member in re.findall(r"data(?:\.|->)values\.(\w+)", section):
    if member != "FIELD" and member not in raw: errors.append("Missing direct raw member: " + member)
if errors:
    raise SystemExit("\n".join(sorted(set(errors))))
print(f"PASS: {len(accessors)} Status Bar numeric accessor references and direct members checked")
