#!/usr/bin/env bash
set -euo pipefail

workspace_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
project_dir="$workspace_dir/projects/gltf_asset_import_test"
godot="$workspace_dir/scripts/godot.sh"

(
  cd -- "$project_dir"
  sha256sum --check ASSET_SHA256SUMS
)
"$godot" --headless --editor --path "$project_dir" --quit
"$godot" --headless --path "$project_dir" --script res://scripts/verify_gltf_assets.gd
