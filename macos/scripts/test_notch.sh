#!/usr/bin/env bash
# Interactive Mac acceptance test. Only the temporary home receives fixture snapshots.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
sed '/^let app = NSApplication.shared$/,$d' "$root/main.swift" > "$scratch/main.swift"
cat "$root/tests/NotchInteractions.swift" >> "$scratch/main.swift"
swiftc "$scratch/main.swift" "$root"/Sources/Host/*.swift -o "$scratch/check"
"$scratch/check" "$scratch/fixture"
