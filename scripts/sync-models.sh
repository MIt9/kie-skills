#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CATALOG="$ROOT/kie-generate/references/model-catalog.md"
TODAY="$(date +%Y-%m-%d)"
FORCE="${1:-}"

if ! command -v kie >/dev/null 2>&1; then
  echo "SKIP: kie CLI not found in PATH" >&2
  exit 0
fi

CURRENT_SYNC="$(grep -oE '<!-- synced: [0-9]{4}-[0-9]{2}-[0-9]{2} -->' "$CATALOG" | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' || true)"

if [ "$FORCE" != "--force" ] && [ "$CURRENT_SYNC" = "$TODAY" ]; then
  echo "OK: model catalog already synced today ($TODAY)."
  exit 0
fi

kie models --refresh --json >/dev/null

python3 - "$CATALOG" "$TODAY" <<'PY'
import json
import re
import subprocess
import sys

catalog_path, today = sys.argv[1], sys.argv[2]

sections = []
for cat in ("image", "video", "audio"):
    raw = subprocess.check_output(["kie", "recommend", cat, "--json"], text=True)
    data = json.loads(raw)
    lines = [f"### {cat.capitalize()}", "", "| Family | Model ID | Tier | Price | Notes |", "|---|---|---|---|---|"]
    for opt in data.get("options", []):
        family = opt.get("family", "")
        model = f"`{opt.get('model', '')}`"
        tier = opt.get("tier") or "-"
        p = opt.get("pricing")
        if p:
            units = ", ".join(p.get("units", []))
            cmin, cmax = p.get("creditsMin"), p.get("creditsMax")
            price = f"{cmin}–{cmax} cr ({units})" if cmin != cmax else f"{cmin} cr ({units})"
        else:
            price = "check `kie cost`"
        desc = (opt.get("description") or "").replace("\n", " ").replace("|", "/")
        if len(desc) > 90:
            desc = desc[:87] + "..."
        lines.append(f"| {family} | {model} | {tier} | {price} | {desc} |")
    sections.append("\n".join(lines))

block = (
    f"<!-- models:start -->\n"
    f"<!-- synced: {today} -->\n\n"
    f"## Live Snapshot (synced: {today})\n\n"
    + "\n\n".join(sections)
    + "\n<!-- models:end -->"
)

with open(catalog_path, "r", encoding="utf-8") as f:
    content = f.read()

pattern = re.compile(r"<!-- models:start -->.*?<!-- models:end -->", re.DOTALL)
if pattern.search(content):
    updated = pattern.sub(block, content)
else:
    updated = content.rstrip() + "\n\n" + block + "\n"

with open(catalog_path, "w", encoding="utf-8") as f:
    f.write(updated)

print(f"Synced model catalog for {today}.")
PY
