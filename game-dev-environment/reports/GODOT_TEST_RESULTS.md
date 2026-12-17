# Godot test results — Phase 2

**Overall result: source-built Godot 4.8 Standard editor launched and passed the headless smoke tests. Visual/GPU rendering and physical input remain unverified because the sandbox is headless.** No claim is made that the official precompiled release binary was downloaded.

| Test | Result | Actual evidence |
|---|---|---|
| Latest stable version selection | PASS (metadata) | Official GitHub Releases API reported `4.8-stable`, published 2026-12-10, not a prerelease. |
| Standard vs. .NET selection | PASS | The `linuxbsd target=editor` build did not build Mono objects; `--version` reports `4.8.stable.custom_build`. |
| Official prebuilt release download | BLOCKED | GitHub release redirects to `release-assets.githubusercontent.com`; TLS failed with curl error 35 on retry. |
| Official source tag and archive | PASS | codeload archive pinned to tag commit `6b1d9928daae3867beddb1110a99468b4b09cf34`; archive SHA-256 recorded in `GODOT_INSTALLATION_REPORT.md`. |
| Source editor build | PASS | SCons completed the LinuxBSD x86_64 editor build in 29:06.40 with two jobs after the documented generated-translation blob adjustment. |
| Engine launch/version | PASS | `scripts/godot.sh --version` returned `4.8.stable.custom_build`. |
| Dynamic dependency check | PASS | `ldd` reported no `not found` shared dependencies. |
| Headless editor project scan/import | PASS | `--headless --editor --path projects/godot_smoke_test --quit` exited 0 and completed filesystem scan/editor initialization. |
| Project-settings template parse | PASS | A copy of `mobile_3d_project.template.godot` opened with the headless editor and exited 0. |
| Real project scene and GDScript | PASS | `test_godot_smoke.sh` launched `main.tscn`; script ran and returned exit 0. |
| 3D scene/render resources | PASS (load only) | Test found the MeshInstance3D/BoxMesh and active Camera3D in the loaded scene. The scene also contains material, environment, and light resources. |
| Input | PASS (programmatic API only) | `Input.action_press` activated the InputMap action and `Input.action_release` cleared it. Direct synthetic key-event parsing did not pass in the headless test, so physical keyboard/touch input is not claimed. |
| 3D physics | PASS | After 120 physics frames, gravity moved the RigidBody3D downward and the body settled within the floor bounds. |
| Pixel/GPU rendering | NOT VERIFIED | No display session, `/dev/dri`, or visible GPU was available. Headless scene/resource tests are not a rendered-frame test. |
| GUI editor interaction / device input | NOT RUN | The editor was launched headlessly; there is no attached display or Android device. |

## Reproduction

```sh
game-dev-environment/scripts/godot.sh --version
game-dev-environment/scripts/test_godot_smoke.sh
```

The passing smoke output includes:

```text
PASS: scene contains the 3D render target
PASS: mesh resource is attached to the render target
PASS: active 3D camera is configured
PASS: programmatic input press reaches the InputMap action
PASS: programmatic input release clears the InputMap state
PASS: scene contains the 3D physics body
PASS: gravity advances the rigid body
PASS: rigid body collides with the static floor
GODOT_SMOKE_PASS: scene, mesh/camera resources, input map, and 3D physics
```

## Known build/test limitations

The release-asset host remains inaccessible; the validated engine is a local source build from the exact official stable tag. GCC initially hit the 3.72 GiB cgroup limit on the generated documentation translation initializer. The recorded helper script embeds the same compressed bytes as an assembly blob; after that adjustment the complete build succeeded. Headless/GPU visual validation and physical input require an interactive display/device and remain outside the evidence available here.
