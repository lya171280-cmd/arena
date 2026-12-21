#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-${HOME}/.local/share/godot-install/editor/Godot_v4.8-stable_linux.x86_64}"
OUT_APK="${PROJECT_DIR}/build/fab-vault-starter.apk"

if [[ ! -x "${GODOT_BIN}" ]]; then
  echo "Godot binary not found at ${GODOT_BIN}" >&2
  echo "Run tools/install_godot.sh first, or set GODOT_BIN=/path/to/godot." >&2
  exit 1
fi

mkdir -p "$(dirname "${OUT_APK}")"
"${GODOT_BIN}" --headless --path "${PROJECT_DIR}" --export-release "Android APK" "${OUT_APK}"
echo "Exported: ${OUT_APK}"
