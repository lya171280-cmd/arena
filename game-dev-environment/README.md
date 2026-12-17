# Godot + Blender + Android development workspace

This directory is the dedicated workspace for the six-phase environment setup. It is intentionally separate from the repository root and keeps reports/configuration under version control while excluding downloaded tools, caches, build outputs, APK/AAB files, and signing keys.

## Phase 1 baseline

- Audit: [`reports/SYSTEM_AUDIT.md`](reports/SYSTEM_AUDIT.md)
- Plan: [`reports/ENVIRONMENT_PLAN.md`](reports/ENVIRONMENT_PLAN.md)
- Constraints: [`reports/RESOURCE_LIMITATIONS.md`](reports/RESOURCE_LIMITATIONS.md)
- Checkpoint: [`reports/PHASE_1_CHECKPOINT.md`](reports/PHASE_1_CHECKPOINT.md)

The baseline is Debian 12 x86_64, headless, two CPUs, a roughly 3.72 GiB cgroup memory limit, no swap, and about 20.7 GB free at audit time. Godot, Blender, Java, Android SDK tools, and Gradle were not installed at that point.

## Phase 2 status

A source-built **Godot 4.8 Standard** editor from official tag commit `6b1d9928…` now runs locally. The official precompiled asset remains blocked at GitHub's release-asset host; the source build reports `4.8.stable.custom_build`. Headless editor initialization, the reusable project template, scene/GDScript, programmatic input, and 3D physics passed. Visual/GPU rendering and physical input remain unverified. See the three `GODOT_*.md` reports and [`reports/PHASE_2_CHECKPOINT.md`](reports/PHASE_2_CHECKPOINT.md) for details.

Run `game-dev-environment/scripts/test_godot_smoke.sh` to repeat the headless test. Local engine binaries and build caches are ignored by Git.

## Directory map

- `projects/` — reproducible smoke tests and isolated plugin samples.
- `configs/` — reusable, non-secret engine and Android configuration.
- `android/export-presets/` — safe-to-share export preset templates/configuration.
- `blender/` — pipeline scripts and model-import support.
- `plugins/` — pinned plugin metadata and focused tests.
- `scripts/` — repeatable setup/validation helpers.
- `reports/` — phase reports and checkpoint records.
- `local-tools/` — local downloads/installations; ignored by Git.

Use the reports as evidence, not as a substitute for running the relevant tool and test. Later phases must update the reports with exact versions, commands, and actual outcomes.
