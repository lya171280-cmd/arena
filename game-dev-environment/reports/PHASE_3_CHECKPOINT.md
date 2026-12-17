# Phase 3 checkpoint — Blender and glTF

**Phase status: BLOCKED — Phase 3 is not complete, and Phase 4 must not start.** A Godot-side asset import test passed, but Blender cannot initialize because required system libraries are absent, so no Blender-to-glTF import/export was tested. The second user-specified repository, `FAB_ASSETS_VAULT`, returned HTTP 403 through the current GitHub integration; no contents or licenses from it were inspected.

**Branch:** `arena/e6102289-arena`

**Previous remotely verified checkpoint:** Phase 2 `5c2d96b250f0c1968d8c94fcecaae34a1453588f`

**Phase 3 payload commit:** `08fd08a3e5bcaf2ca3073e4cfc7bdb5bb80cb3e7` — `Phase 3: verify Godot asset imports and record Blender blockers`

## Work saved

- Added a reproducible Godot 4.8 headless asset-import fixture, checksum manifest, provenance/license notes, and runner. Selected assets from the accessible `GODOT_UNIVERSAL_TOOLKIT` commit `e0c7397aeb7c7bb3da21065b8e3407805ffdad68` include a Poly Haven photogrammetry rock set with color/normal/roughness maps and a Kenney rigged character plus separate idle animation.
- The Godot import test passed with six textured mesh instances, 45-bone character and animation skeletons, 45/45 matching ordered bone names, a non-zero-duration 42-track `Idle` clip, and measured bounds. It is not a Blender test or a rendered/visual animation test. The character Y extent is 3.764686 Godot units and needs production-scale review.
- Installed Blender Foundation `bpy` 5.0.1 into a local ignored CPython 3.11 venv after verifying the wheel's published SHA-256. The package install succeeded, but the runtime import did not.
- Recorded the separate `FAB_ASSETS_VAULT` access failure without assuming its visibility or license terms.

## Verification and exact blockers

- `scripts/test_gltf_assets.sh`: **PASS**, exit 0 from a fresh Godot cache; fixture checksums, material texture assignments, mesh surfaces, skeletons, rig match, animation resource, and numeric bounds passed.
- `scripts/test_godot_smoke.sh`: **PASS**, exit 0; Phase 2 scene/input-map/physics regression passed.
- Blender import probe: **FAIL / BLOCKED**, exit 1 with `ImportError: libXrender.so.1: cannot open shared object file`. `ldd` additionally reports missing `libXfixes.so.3`, `libXi.so.6`, `libxkbcommon.so.0`, `libSM.so.6`, `libICE.so.6`, and `libGL.so.1`. See `BLENDER_SETUP_REPORT.md`.
- `FAB_ASSETS_VAULT`: GitHub API and `gh api` returned HTTP 403 `Resource not accessible by integration`; `git ls-remote` also returned HTTP 403. No asset inspection/testing occurred. See `ASSET_SOURCE_ACCESS_REPORT.md`.
- Blender's glTF importer/exporter, Blender UI, real Blender-to-glTF model/material/texture round-trip, Blender-side skeleton/animation and scale checks, pixel rendering, and visual playback remain **NOT VERIFIED**.

## Remote verification

Payload commit `08fd08a3e5bcaf2ca3073e4cfc7bdb5bb80cb3e7` was pushed to `origin/arena/e6102289-arena`. `git ls-remote` matched the local payload SHA. The Blender, asset-access, and glTF test reports, test runner, checksum manifest, and source asset/license paths were confirmed present in the fetched remote-tracking commit. The remote character GLB was read back and its SHA-256 matched `ddcc2dc4e18f6a6b850978ec993de901d62047e3c67550f00d0b585301febaac`.

The local Blender venv and shallow upstream checkout remain under Git-ignored `local-tools/`; no installed tool binaries, Blender wheel, or caches were staged. The asset fixture and reports are versioned.

## Follow-up attempts after the initial blocked checkpoint

- Retried alternate `FAB_ASSETS_VAULT` access routes: `git ls-remote` remained HTTP 403; codeload `main` and `master` archives returned HTTP 404; public repository search found no exact match. No asset contents were obtained, and repository visibility/default branch remain unconfirmed.
- Checked whether the missing Blender libraries could be built locally. GCC/make are present, but autotools, CMake, Meson/Ninja, and required graphics/X11 development headers are absent. No source-build or further package installation was attempted.
- Phase 3 remains blocked; Phase 4 has not started.

## Required before resuming Phase 3

1. Provide an approved package source for the missing OS libraries (at least the SONAMEs above), or another trusted Blender distribution with available dependencies. Re-run the Blender import probe and confirm the glTF import/export operators are actually available.
2. Make `FAB_ASSETS_VAULT` readable to the current Arena GitHub integration or publicly readable. Inspect actual files and licenses before choosing an asset.
3. Perform and record a real Blender-to-glTF round-trip with a licensed non-primitive model, material, and texture. Where the selected source supports it, verify skeleton/animation and scale in Blender and then import the exported file in Godot. Update the tests/reports with observed output; do not infer visual success from headless resources.
4. Commit and push the completed Phase 3 evidence, write the final Phase 3 checkpoint, and remotely verify it. **Only after that checkpoint is verified may Phase 4 begin.**
