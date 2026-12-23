#!/usr/bin/env bash
# Runs every pure Dart example in bin/ and stores its output in
# tool/outputs/<name>.txt so that the book shows real output.
set -euo pipefail
cd "$(dirname "$0")/.."
for f in bin/*.dart; do
  name=$(basename "$f" .dart)
  dart "$f" > "tool/outputs/$name.txt" 2>&1 || { echo "FAILED: $f"; cat "tool/outputs/$name.txt"; exit 1; }
  echo "ok  $f"
done
