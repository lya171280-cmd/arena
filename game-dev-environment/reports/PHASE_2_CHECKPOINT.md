# Phase 2 checkpoint — Godot 4 installation and configuration

**Phase status: Completed using the official stable source tag, with documented limits.** The upstream precompiled binary download remains blocked, but a local Standard editor built from the official `4.8-stable` source was launched and exercised. Pixel/GPU rendering and physical input were not verified in this headless sandbox.

**Branch:** `arena/e6102289-arena`

**Phase payload commit:** `202fff9e55b4e687f07523267a950efe60d38089` — `Phase 2: build Godot 4.8 Standard and verify smoke project`

## Completed work

- Identified official latest stable Godot 4 tag `4.8-stable` and selected the Standard/non-Mono configuration.
- Retried the official precompiled release download; GitHub's release-asset host remains unreachable. Switched to the exact official source tag available via codeload and built a local editor.
- Added the CLI wrapper, reusable mobile 3D project settings template, real smoke project, repeatable test runner, and a documented low-memory build helper for the large generated translation payload.
- Opened the project and settings template in headless editor mode. The real project passed GDScript, programmatic InputMap press/release, mesh/camera scene-resource, gravity, and floor-collision checks.

## Installed tools and versions

- Godot: `4.8.stable.custom_build` (Standard/non-Mono source build), binary SHA-256 `6f685666742558d4cee00e723842c2ff309641d452a87034d753c341af3434eb`.
- Official source tag commit: `6b1d9928daae3867beddb1110a99468b4b09cf34`; source archive SHA-256 `74132e9628bb6ca0875109f10db5ac919b7e458b35d532f09e26a3194146021d`.
- Build tools local to the ignored workspace: Python 3.11.2, SCons 4.11.1, pkgconf 3.0.7.post0, `zstandard` 0.26.0; system GCC 12.2.0.
- No system packages were installed. The precompiled release asset itself was not downloaded.

## Tests and actual results

- `scripts/godot.sh --version`: **PASS**, output `4.8.stable.custom_build`.
- `scripts/test_godot_smoke.sh`: **PASS**, exit 0; headless editor project scan and scene/script/3D-physics smoke run passed.
- Settings template parse in headless editor: **PASS**, exit 0.
- `ldd` dependency check: **PASS**, no missing shared libraries.
- Pixel/GPU rendering: **NOT VERIFIED**; no display, `/dev/dri`, or graphics libraries were available. Mesh/camera/environment resources loaded, but no rendered frame was captured.
- Physical keyboard/touch input: **NOT VERIFIED**; direct synthetic key-event parsing did not pass in headless mode. Programmatic InputMap action press/release did pass.
- An initial full editor build was killed by the memory ceiling on Godot's generated translation initializer; after embedding the unchanged 28,815,166-byte payload as a binary object, the editor build completed in 29:06.40.

## Files saved in the Phase 2 payload commit

- `game-dev-environment/README.md`
- `game-dev-environment/configs/godot/mobile_3d_project.template.godot`
- `game-dev-environment/projects/godot_smoke_test/` — project config, scene, GDScript, UID, and README.
- `game-dev-environment/scripts/godot.sh`
- `game-dev-environment/scripts/test_godot_smoke.sh`
- `game-dev-environment/scripts/prepare_godot_translation_blob.py`
- Updated `ENVIRONMENT_PLAN.md`, `RESOURCE_LIMITATIONS.md`, and all three `GODOT_*.md` reports.

The engine binary, source tree, SDK/build caches, and test logs remain under the Git-ignored `local-tools/` directory; they were not pushed.

## Remote push verification

The phase payload commit was pushed to `origin` on `arena/e6102289-arena`. `git ls-remote` returned the same SHA as local `HEAD` (`202fff9e55b4e687f07523267a950efe60d38089`). A fetch of the remote branch succeeded; the Godot reports, smoke project, CLI wrapper, test runner, and translation helper were readable from the remote commit. The Phase 1 checkpoint is an ancestor.

## Remaining limits

- The official precompiled GitHub release-asset host remains blocked; this is a source build from the official stable tag, not the upstream precompiled binary.
- Visual/GPU rendering, GUI operation, physical input, and device behavior need a display/GPU/Android device to validate.
- Blender, plugins, Java, Android SDK/build tools, export templates, and APK generation remain for later phases.
