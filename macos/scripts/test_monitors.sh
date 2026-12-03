#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
cp "$root/tests/IslandMonitors.swift" "$scratch/main.swift"
swiftc "$scratch/main.swift" "$root"/Sources/Host/*.swift -o "$scratch/check"
"$scratch/check"
swiftc "$root/Sources/Host/IslandModules.swift" "$root/tests/IslandModulePreferences.swift" -o "$scratch/modules"
"$scratch/modules"
swiftc "$root"/Sources/Host/*.swift "$root/tests/WirelessPins.swift" -o "$scratch/pins"
"$scratch/pins"
