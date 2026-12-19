#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
fail=0

if [[ ! -f "$root/tools/fetch-zig.sh" ]]; then
  echo "FAIL: tools/fetch-zig.sh is missing"
  exit 1
fi

versions="$(grep -rhoE '0\.18\.0-dev\.[0-9]+\+[0-9a-f]+' \
  "$root/README.md" "$root/.github/workflows/ci.yml" "$root/tools/fetch-zig.sh" \
  | sort -u)"
count="$(printf '%s\n' "$versions" | grep -c . || true)"
if [[ "$count" != "1" ]]; then
  echo "FAIL: zig pin differs across files: $count versions"
  printf '%s\n' "$versions"
  fail=1
fi

sha="$(grep -oE '[0-9a-f]{64}' "$root/tools/fetch-zig.sh" | head -1 || true)"
if [[ -z "$sha" ]]; then
  echo "FAIL: no sha256 constant in tools/fetch-zig.sh"
  fail=1
fi

if [[ "$fail" != "0" ]]; then
  exit 1
fi
echo "PASS: zig pin $versions sha ${sha:0:12}"
