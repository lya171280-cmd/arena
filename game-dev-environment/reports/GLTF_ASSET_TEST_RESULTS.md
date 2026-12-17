# glTF asset test results — Phase 3

**Godot asset-import fixture status: PASS. Blender interchange status: NOT TESTED (blocked).**

**Date:** 2026-12-17

**Engine:** local Godot `4.8.stable.custom_build`, Standard/non-Mono.

## Tested fixtures and provenance

Both selected fixtures are from public `lya171280-cmd/GODOT_UNIVERSAL_TOOLKIT` at commit `e0c7397aeb7c7bb3da21065b8e3407805ffdad68`.

1. **Poly Haven rock-moss photogrammetry set** from `PHOTOREALISTIC_ASSETS/models/props/rock_moss_set_01/`: one glTF, binary geometry, and color, normal, and roughness/metallic 2K images. The upstream `PHOTOREALISTIC_REPORT.md` identifies these photogrammetry models as Poly Haven assets under CC0. The fixture preserves all image bytes and puts them at the relative paths declared by the glTF.
2. **Kenney Animated Characters Protagonists**: `character-medium.glb` and the separate `idle.glb`. The copied upstream `License.txt` identifies the pack as CC0 1.0; attribution to Kenney is optional.

Asset paths, source layout repair, and license evidence are documented in `projects/gltf_asset_import_test/ASSET_PROVENANCE.md`.

## Exact test and observed results

`game-dev-environment/scripts/test_gltf_assets.sh` first verifies the committed fixture files against `projects/gltf_asset_import_test/ASSET_SHA256SUMS`, then runs the headless Godot editor import and `scripts/verify_gltf_assets.gd`. The final run exited **0**.

- Textured rock glTF: **6** `MeshInstance3D`s, **6** mesh surfaces, and **18** imported material texture slots (color, normal, and roughness/metallic assignments over the six surfaces). The finite aggregate X/Y/Z bounds measured `(8.004604, 1.768320, 6.948765)` Godot units.
- Character model: **1** skeleton with **45** bones. Finite aggregate X/Y/Z bounds measured `(3.618583, 3.764686, 1.048144)` Godot units. The Y extent is about 3.76 units, so this character asset may need a deliberate scale adjustment for a human-sized game; this test measures and reports scale, but does not silently rescale it or establish a real-world calibration.
- Separate idle GLB: one 45-bone skeleton; Godot exposes the `0_Targeting Pose` and `Idle` animation resources, with a non-zero-duration `Idle` clip and **42** imported tracks. The model and animation scenes' skeleton bone names/order match **45/45**, supporting rig compatibility at the resource level.
- Final editor import/test emitted no missing-texture warnings. The repeatable test source and sample assets are committed in `projects/gltf_asset_import_test/`.

An initial import exposed an upstream packaging inconsistency: the glTF URIs point to `textures/rock_moss_set_01_*.jpg`, but the repository stores the image blobs beside the glTF with a `textures_` filename prefix. The fixture reproduces the declared URI paths while preserving image bytes; with that correction, the textured import checks pass. The correction is described in the provenance file rather than silently rewriting the glTF.

## Scope boundary

This is a **Godot import/resource test**, not a Blender round-trip. It verifies imported mesh/material texture references, skeleton and animation resources, and numeric bounds in Godot headless mode. It does not prove that a Blender UI or Blender's glTF importer/exporter runs, that a rendered texture looks correct, that animation playback looks correct, or that scale is calibrated. Blender's installed `bpy` module fails on missing system shared libraries; see `BLENDER_SETUP_REPORT.md`. `FAB_ASSETS_VAULT` also remains inaccessible; see `ASSET_SOURCE_ACCESS_REPORT.md`.
