#!/usr/bin/env bash
set -euo pipefail

workspace_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
project_dir="$workspace_dir/projects/godot_smoke_test"
godot="$workspace_dir/scripts/godot.sh"

"$godot" --headless --editor --path "$project_dir" --quit
"$godot" --headless --path "$project_dir"
