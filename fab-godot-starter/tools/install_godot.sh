#!/usr/bin/env bash
set -euo pipefail

GODOT_VERSION="4.8-stable"
EDITOR_ZIP="Godot_v4.8-stable_linux.x86_64.zip"
TEMPLATES_TPZ="Godot_v4.8-stable_export_templates.tpz"
BASE_URL="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}"
INSTALL_DIR="${HOME}/.local/share/godot-install"
TEMPLATE_DIR="${HOME}/.local/share/godot/export_templates/4.8.stable"
DOWNLOAD_DIR="${INSTALL_DIR}/downloads"

mkdir -p "${DOWNLOAD_DIR}" "${TEMPLATE_DIR}"

echo "Downloading Godot ${GODOT_VERSION} editor..."
curl -L --fail -o "${DOWNLOAD_DIR}/${EDITOR_ZIP}" "${BASE_URL}/${EDITOR_ZIP}"

echo "Downloading export templates..."
curl -L --fail -o "${DOWNLOAD_DIR}/${TEMPLATES_TPZ}" "${BASE_URL}/${TEMPLATES_TPZ}"

echo "Installing editor..."
rm -rf "${INSTALL_DIR}/editor"
mkdir -p "${INSTALL_DIR}/editor"
unzip -o "${DOWNLOAD_DIR}/${EDITOR_ZIP}" -d "${INSTALL_DIR}/editor"
chmod +x "${INSTALL_DIR}/editor/Godot_v4.8-stable_linux.x86_64"

echo "Installing export templates..."
rm -rf "${TEMPLATE_DIR}"
mkdir -p "${TEMPLATE_DIR}"
unzip -o "${DOWNLOAD_DIR}/${TEMPLATES_TPZ}" -d "${TEMPLATE_DIR}"

cat <<'EOF'

Installed.
Run the editor with:
  ~/.local/share/godot-install/editor/Godot_v4.8-stable_linux.x86_64 --path fab-godot-starter

For Android APK export you also need:
  - JDK 17
  - Android SDK command-line tools, platform-tools, build-tools, and an Android platform
  - Godot Android export templates (installed above)
Then run:
  ~/.local/share/godot-install/editor/Godot_v4.8-stable_linux.x86_64 --headless --path fab-godot-starter --export-release "Android APK" fab-godot-starter/build/fab-vault-starter.apk
EOF
