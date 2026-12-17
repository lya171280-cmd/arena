#!/usr/bin/env bash
set -euo pipefail

workspace_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
godot_bin="${GODOT4_BIN:-$workspace_dir/local-tools/godot/source/bin/godot.linuxbsd.editor.x86_64}"

if [[ ! -x "$godot_bin" ]]; then
  printf 'Godot 4 executable not found or not executable: %s\n' "$godot_bin" >&2
  printf 'Build/install Godot locally or set GODOT4_BIN to an executable path.\n' >&2
  exit 127
fi

exec "$godot_bin" "$@"
