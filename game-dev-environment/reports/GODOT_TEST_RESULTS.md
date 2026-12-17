# Godot test results — Phase 2

**Overall result: BLOCKED / NOT RUN.** The official Godot binary could not be downloaded. No Godot executable or runnable smoke-test project exists in this checkpoint. No engine behavior is reported as successful.

| Test | Result | Evidence / reason |
|---|---|---|
| Identify latest stable Godot 4 release | PASS (metadata only) | Official GitHub Releases API reported `4.8-stable`, published 2026-12-10, `prerelease: false`. |
| Select Standard, non-.NET asset | PASS (selection only) | Asset identified as `Godot_v4.8-stable_linux.x86_64.zip`, not the separate `_mono_` build. |
| Verify downloaded binary digest | NOT RUN | No binary bytes were received; the API's published SHA-256 metadata is recorded in `GODOT_INSTALLATION_REPORT.md` but could not be compared with a file. |
| Install / run `godot --version` | BLOCKED | Official release-asset TLS connection failed after retries (`curl` error 35). |
| Create/import/run a real Godot project | NOT RUN | No engine was installed; creating project files without an executable would not satisfy this test. |
| Scene creation and GDScript execution | NOT RUN | No engine runtime. |
| Rendering | NOT RUN | No engine runtime; Phase 1 also found no display or visible GPU path. |
| Input handling | NOT RUN | No engine runtime or active test window. |
| 3D physics | NOT RUN | No engine runtime. |

## Exact download blocker

The GitHub API and release metadata were reachable. The official release download redirected to `release-assets.githubusercontent.com`; the HTTPS connection failed with `SSL_ERROR_SYSCALL`. An API asset request also returned HTTP 302 to that host. The download was retried twice; no partial binary was retained. This is a network delivery limitation, not a Godot compatibility or hardware test result.

## Retest steps after access is restored

1. Download the exact official Standard asset and verify SHA-256 `df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893` against the bytes.
2. Extract and run the editor and CLI; record `--version` output.
3. Create and run a real 3D project with a scene, GDScript assertions, input handling, and a physics interaction.
4. Capture a rendering test result separately from headless scene/script/physics results, noting the sandbox's missing display/GPU path.
5. Update these reports only with actual observed results, then create a new Phase 2 checkpoint.
