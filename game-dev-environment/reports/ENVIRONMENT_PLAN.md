# Environment plan — Phase 1

## Goal and scope

Prepare this checkout for a reproducible Godot 4 Standard (non-.NET) and Blender-to-glTF workflow, with Android ARM64 export as a later, separately verified milestone. Phase 1 is audit and workspace preparation only: no software has been installed yet.

## Workspace layout

The dedicated workspace is `game-dev-environment/`:

- `reports/` — phase reports and checkpoint attestations.
- `projects/` — disposable, reproducible Godot smoke-test and plugin test projects.
- `configs/godot/` — reusable Godot settings and import/export configuration that is safe to version.
- `configs/android/` and `android/export-presets/` — Android setup notes and export presets; signing secrets do not belong here.
- `blender/` — Blender automation and glTF pipeline support.
- `plugins/` — pinned plugin source references, compatibility notes, and test material.
- `scripts/` — repeatable audit, test, and export helper scripts.
- `local-tools/` — reserved for local downloads/installations; ignored by Git so binaries and caches are not accidentally committed.

The workspace `.gitignore` excludes local tool payloads, editor caches, generated build output, APK/AAB files, and signing-key files while retaining source projects, reports, scripts, and export presets.

## Phase gates

Each phase is independent, evidence-based, and must be committed, pushed to the current branch, and remotely verified before the next phase starts.

1. **System audit — this phase.** Record operating system, resources, existing tools, constraints, and a clean workspace. Do not install packages without a later phase-specific need.
2. **Godot.** Obtain the latest stable Godot 4 **Standard** release (not .NET), record its exact version and source, expose a local CLI if practical, and create a small project. Verify headless/editor startup, scene load, GDScript execution, visible rendering where available, input handling, and 3D physics; retain logs/results and document the effect of the headless renderer.
3. **Blender and glTF.** Install Blender only if the available distribution and resources permit. Record exact version/source and a repeatable export route. Export a non-primitive, licensed test model with actual material/texture and, where a suitable model is available, rig/skeleton and animation; import it into Godot and inspect scale, material, texture, skeleton, and animation results. Do not report success based only on a written guide or an unexecuted script.
4. **Plugins.** Research a small set of actively maintained, Godot-4-compatible plugins against their upstream source, license, engine-version declarations, dependencies, and release history. Pin exact revisions. Install each selected plugin in an isolated test project and exercise its documented core feature; record reproducible results and compatibility issues. Prefer tested coverage across character movement, camera, vehicle/physics, animation, terrain/environment, navigation/AI, UI, profiling, and asset workflow over a large untested plugin count.
5. **Android export.** Inspect any available Java first. Install a compatible JDK, Android command-line/platform/build tools, and Godot export templates only if reachable and within disk limits. Configure a non-secret test signing setup and ARM64 presets. Export a real APK from a minimal Godot project; validate package structure, package ID, ABI, and signature with available Android tools. Without an attached device, clearly limit verification to static/package-tool checks and do not claim an install test.
6. **Final audit and backup.** Re-run the tests, reconcile all reports, check repository history and the remote branch, identify anything still blocked, and produce the final index/setup guide. Never represent an unexecuted operation as successful.

## Source, integrity, and repository policy

- Prefer official vendor releases and upstream plugin/asset repositories. Record the release URL, version or commit, and published checksums/signatures when available; verify downloads before execution.
- Check available disk before each large download and avoid cloning full asset vaults when selected files or a shallow checkout are sufficient.
- Store generated editor state, SDK caches, build trees, and APK/AAB output locally; commit source, configuration, tests, and reports instead. Never commit signing keys, passwords, tokens, or other secrets.
- Keep existing repository content intact unless it has first been inspected. All work stays on the current Arena branch; each phase has its own clear checkpoint commit and remote-ref verification.

## Phase 1 result

The machine and tool inventory are documented in `SYSTEM_AUDIT.md`; current resource constraints and their mitigations are in `RESOURCE_LIMITATIONS.md`. No installation or package-manager operation was performed during Phase 1.

## Phase 2 result

The official stable source tag `4.8-stable` was built as a non-Mono LinuxBSD editor after the official release-asset download failed. The local CLI wrapper, a reusable 3D project-settings template, and a real headless smoke project now exist. Scene/GDScript, programmatic InputMap, and 3D physics tests pass. Pixel/GPU rendering and physical input remain unverified because the sandbox has no display/device; this limitation is explicit in `GODOT_TEST_RESULTS.md`. Preserve the local source build and helper script; do not claim it is the official precompiled release binary.

## Phase 3 result — blocked

A Godot 4.8 headless import test now exercises licensed textured, rigged, and animated glTF/GLB fixtures from the accessible `GODOT_UNIVERSAL_TOOLKIT` commit `e0c7397aeb7c7bb3da21065b8e3407805ffdad68`. The official Blender Foundation `bpy` 5.0.1 CPython 3.11 wheel was SHA-256 verified and installed locally, but Blender initialization fails because seven required X11/GL shared libraries are missing. No Blender-to-glTF operation was run. `FAB_ASSETS_VAULT` is inaccessible to the current GitHub integration (HTTP 403); its contents and licenses were not inspected. These are acceptance blockers, not completed items. See `BLENDER_SETUP_REPORT.md`, `GLTF_ASSET_TEST_RESULTS.md`, and `ASSET_SOURCE_ACCESS_REPORT.md`. Do not start Phase 4 until Blender can initialize and the required second asset source has been inspected/tested, then complete a real Blender-to-glTF round trip.
