# Godot glTF asset-import fixture

A focused Godot 4.8 headless importer check using licensed, real assets selected from the accessible `GODOT_UNIVERSAL_TOOLKIT` repository. It checks a textured photogrammetry glTF, a skinned character GLB, a separate idle-animation GLB with a 45/45 matching ordered rig, and finite/non-degenerate imported bounds. The measured character bounds are reported for review rather than silently rescaled. See [`ASSET_PROVENANCE.md`](ASSET_PROVENANCE.md) for upstream commit, paths, and license notes.

The runner verifies the committed binary fixtures against [`ASSET_SHA256SUMS`](ASSET_SHA256SUMS) before importing them. Run from the repository root:

```sh
game-dev-environment/scripts/test_gltf_assets.sh
```

This is a Godot importer test only. Blender's `bpy` wheel was installed and hash-verified, but Blender could not be imported because required OS libraries are absent; therefore it does **not** claim a Blender round-trip. The separate `FAB_ASSETS_VAULT` repository is also inaccessible to the current GitHub integration (HTTP 403). Both blockers are recorded in the Phase 3 reports.
