# Godot + Blender + Android development workspace

This directory is the dedicated workspace for the six-phase environment setup. It is intentionally separate from the repository root and keeps reports/configuration under version control while excluding downloaded tools, caches, build outputs, APK/AAB files, and signing keys.

## Phase 1 baseline

- Audit: [`reports/SYSTEM_AUDIT.md`](reports/SYSTEM_AUDIT.md)
- Plan: [`reports/ENVIRONMENT_PLAN.md`](reports/ENVIRONMENT_PLAN.md)
- Constraints: [`reports/RESOURCE_LIMITATIONS.md`](reports/RESOURCE_LIMITATIONS.md)
- Checkpoint: [`reports/PHASE_1_CHECKPOINT.md`](reports/PHASE_1_CHECKPOINT.md)

The baseline is Debian 12 x86_64, headless, two CPUs, a roughly 3.72 GiB cgroup memory limit, no swap, and about 20.7 GB free at audit time. Godot, Blender, Java, Android SDK tools, and Gradle were not installed. No software was installed in Phase 1.

## Phase 2 status

The latest stable official Godot 4 Standard release was identified as **4.8-stable**, but the binary download is blocked by the sandbox's inability to connect to GitHub's release-asset host. Godot was not installed and no Godot tests ran. See [`reports/GODOT_INSTALLATION_REPORT.md`](reports/GODOT_INSTALLATION_REPORT.md), [`reports/GODOT_CONFIGURATION.md`](reports/GODOT_CONFIGURATION.md), [`reports/GODOT_TEST_RESULTS.md`](reports/GODOT_TEST_RESULTS.md), and [`reports/PHASE_2_CHECKPOINT.md`](reports/PHASE_2_CHECKPOINT.md) for exact evidence and the retest gate.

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
