#!/usr/bin/env bash
# check-agents-md.sh — validate an AGENTS.md convention file.
# Usage: ./check-agents-md.sh ./AGENTS.md
set -euo pipefail
f="${1:-AGENTS.md}"
[ -f "$f" ] || { echo "no such file: $f" >&2; exit 1; }
rc=0
for section in "Build" "Layout" "Conventions"; do
  grep -qi "^##.*$section" "$f" || { echo "missing section: $section"; rc=1; }
done
if ls mcp/*.json >/dev/null 2>&1; then
  python3 - <<'EOF' || rc=1
import json, glob, sys
for p in glob.glob("mcp/*.json"):
    m = json.load(open(p))
    tools = m.get("tools", [])
    if len(tools) > 6:
        print(f"{p}: tool surface too large ({len(tools)} > 6)")
        sys.exit(1)
    if m.get("transport") != "stdio":
        print(f"{p}: expected stdio transport")
        sys.exit(1)
print("mcp manifests ok")
EOF
fi
exit $rc