# FAB Vault Godot Starter

A Godot 4.8 **playable mini-game** built with real assets from your GitHub vault
[`FAB_ASSETS_VAULT`](https://github.com/lya171280-cmd/FAB_ASSETS_VAULT) instead of
AI-generated placeholders.

**FAB Vault Arena** — a 60-second collect-and-survive game:

- Play as the **Warrior** (FBX) with a chase camera
- Move with WASD/arrows on desktop or a virtual touch joystick on mobile
- Collect **gold orbs** (+10) and the rotating **Viking Axe** (GLB, +50)
- Avoid the **red hunters** (-15) that bounce around the arena
- Beat the clock and your best score

## Quick start

### Option A: Cloud build (no local setup) — recommended

Just push this project to GitHub. The workflow `.github/workflows/build-apk.yml`
builds the APK automatically on GitHub's runners (they have JDK + Android SDK)
and publishes it as a GitHub Release named `apk-latest`:

1. Push the branch (or trigger the workflow from the Actions tab).
2. Wait ~5 minutes for the run to finish.
3. Download `fab-vault-starter.apk` from
   `https://github.com/<owner>/<repo>/releases/tag/apk-latest`
4. Install it on your Android device (enable "install from unknown sources").

### Option B: Local build

1. Install Godot 4.8 and export templates:

   ```bash
   bash tools/install_godot.sh
   ```

2. Refresh the selected assets from the vault (requires `gh` auth):

   ```bash
   python3 tools/fetch_fab_assets.py
   ```

3. Open the project once in Godot so FBX/GLB files are imported:

   ```bash
   ~/.local/share/godot-install/editor/Godot_v4.8-stable_linux.x86_64 --path fab-godot-starter
   ```

4. Export the Android APK:

   ```bash
   bash tools/export_apk.sh
   ```

   Output: `fab-godot-starter/build/fab-vault-starter.apk`

The APK is debug-signed with a generated keystore, so it installs directly on
any Android device for personal testing. For store release later, configure a
real release keystore in the export preset.

## Android export requirements

Godot needs these installed before APK export:

- JDK 17
- Android SDK command-line tools
- Android platform and build-tools
- Godot 4.8 export templates (installed by `tools/install_godot.sh`)

In the export preset, change `package/unique_name` from
`com.yourname.fabvaultstarter` to your own package ID before release.

## Assets used

See `data/selected_assets.json`. The starter intentionally uses direct
FBX/GLB files from `FAB_FREE_local`, not the split ZIP parts (`.001`, `.002`, ...)
that dominate the vault, so Godot can import them directly.

The vault also contains `MANIFEST/godot_ranked.json`, `inventory.jsonl`, and
`tiers.json`. Use those for the next step: a searchable asset browser. See
`docs/ideas.md`.

## Connections used / suggested

- **GitHub**: `FAB_ASSETS_VAULT` is the asset source and manifest source.
- **Google Sheets**: good place for an asset shortlist tracker (selected assets,
  license status, import status, APK test result).
- **Notion**: good place for the project brief and build notes.
- **Linear**: good place for tasks such as "extract rocks pack", "add Supabase
  leaderboard", "test APK on device".
- **Supabase**: optional backend later (leaderboard, cloud saves, asset metadata).
- **Figma**: optional UI design for the asset browser before implementing it in Godot.
- **Dropbox / Google Drive**: optional backup/share location for APKs and extracted packs.

## License note

The vault description says the assets are for personal use and not for
redistribution. Keep this starter private or verify each asset's license before
publishing an APK that includes them.
