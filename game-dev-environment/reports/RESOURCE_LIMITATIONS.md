# Resource limitations — Phase 1

**Measured:** 2026-12-17, in the current Arena sandbox. Values are a point-in-time snapshot and must be rechecked before large downloads or builds.

| Limitation | Evidence | Consequence | Mitigation / acceptance boundary |
|---|---|---|---|
| Low memory ceiling | Linux reports about 3.85 GiB total; cgroup maximum is 3,997,061,120 bytes (about 3.72 GiB); no swap | Blender, an editor, Java/Gradle, and SDK tools running together may exhaust memory. Large lightmaps, high-poly scenes, source builds, and concurrent export tasks are risky. | Close unused applications; use small test scenes/models; prefer released binaries over source builds; run one build at a time. Record a failure rather than silently reducing test scope. |
| Two available CPUs | `nproc` is 2 and the cgroup cpuset is 0–1 | Compiles and imports may be slow; unrestricted parallel jobs can amplify memory pressure. | Keep build/import concurrency conservative (one or two jobs); avoid full engine/source compilation unless explicitly justified. |
| Finite storage | About 20.7 GB free on the workspace filesystem at audit time | A full Android SDK plus caches, Blender, Godot, plugins, and asset collections can consume a substantial portion of the available disk. | Check `df` immediately before installation; install only required Android platform/build-tools; use selected or shallow asset checkouts; keep caches and exported builds out of Git. Stop before a download if space is insufficient. |
| Headless sandbox | No `DISPLAY`, Wayland session, `/dev/dri`, or discovered graphics diagnostic tools | Editor UI interaction, GPU rendering, frame-rate claims, device-specific rendering, and visual-quality checks are not demonstrated here. | Use Godot's headless CLI and software/compatibility paths if supported. Record whether the test covered import/scene logic only or actual rendering. Do not infer physical-device performance. |
| No Android device or platform tools | `adb`, `sdkmanager`, Java, and Gradle were not found; no handset is attached in the audit | Installation on a real phone and runtime compatibility cannot be claimed from the current baseline. | If SDK/JDK can be installed, build a real APK and use package/signature validation tools. Report static validation separately from `adb install`/device testing. |
| No existing engine/art tools | Godot and Blender commands were absent | There is no pre-existing project/editor configuration to reuse or use as a baseline. | Install and record exact stable versions in their dedicated phases; preserve all artifacts created by later verified phases. |
| Potential distribution-host restrictions | Network availability for each vendor distribution endpoint has not been tested in Phase 1 | A vendor's direct binary download may be unreachable even when GitHub-hosted source or metadata is reachable. | Test the official download path only when needed. Do not substitute an unofficial binary or claim an installation if a verified official distribution cannot be obtained; record the exact blocker and stop at the phase gate if intervention is required. |
| Non-root account | UID 1001; `/opt` is not writable; presence of `sudo` was observed but privilege was not tested | System-wide package installation may not be available or appropriate. | Prefer a user-local or portable installation. If system privileges become essential, stop and document the exact prerequisite rather than bypassing controls. |

## Phase 2 observations (2026-12-17)

- The official Godot release-asset host remains unreachable, but the official `4.8-stable` source archive from codeload was available and built successfully as a non-Mono editor.
- The first GCC build attempts were killed by the cgroup memory limit while compiling Godot's 127 MB generated documentation-translation initializer, even with one job. The same 28,815,166-byte compressed payload was moved to a binary `.incbin` object by the reproducible helper `scripts/prepare_godot_translation_blob.py`; no translation bytes were omitted. The full editor then built successfully with two jobs.
- Godot headless scene/script/input-API/physics tests pass. The missing display/GPU still prevents pixel-rendering and physical keyboard/touch validation.

## Phase 3 observations (2026-12-17)

- A Blender Foundation `bpy` 5.0.1 CPython 3.11 wheel (374,257,847 bytes; published and downloaded SHA-256 matched) installed into an isolated local venv. Import fails before Blender initializes because `libXrender.so.1`, `libXfixes.so.3`, `libXi.so.6`, `libxkbcommon.so.0`, `libSM.so.6`, `libICE.so.6`, and `libGL.so.1` are missing. No matching apt candidate or cached `.deb` was available, and no system package was installed. See `BLENDER_SETUP_REPORT.md`.
- A headless Godot 4.8 fixture import passed for selected licensed source assets, but it is not a Blender interchange test. The character's imported Y extent is about 3.76 Godot units; production scale must be reviewed rather than assumed.
- GitHub returned HTTP 403 for `FAB_ASSETS_VAULT` through both API/git and the Arena integration. Its contents and licensing remain unknown and uninspected.
- Current free disk was about 14 GB after the selected shallow source checkout and local Blender module installation. Recheck before Android SDK/NDK or other large downloads.

## Current go/no-go assessment

- **Phase 1:** Go; audit and dedicated workspace preparation completed without package installation.
- **Phase 2:** Source-built Godot Standard is available and headless tests pass; visual rendering remains an explicit limitation.
- **Phase 3:** **Blocked.** No usable Blender runtime or Blender-to-glTF result; second requested asset repository inaccessible. Do not proceed to Phase 4 until both blockers are resolved and Phase 3 is fully reverified and remotely checkpointed.
- **Plugins/assets:** Select small, license-compatible sources and pin revisions. Avoid downloading an entire asset vault into this limited filesystem.
- **Android APK:** Plausible only after verified JDK/SDK/export-template setup. Real-device installation is outside the evidence available at audit time.
