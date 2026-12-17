# Godot configuration — Phase 2

**Status: applied and headless-validated, with display/device limits.** A source-built Godot 4.8 Standard editor is available through the workspace CLI wrapper. No global PATH or system configuration was changed.

## CLI access

Run from the repository root:

```sh
game-dev-environment/scripts/godot.sh --version
game-dev-environment/scripts/test_godot_smoke.sh
```

`scripts/godot.sh` resolves the local source-built editor at `local-tools/godot/source/bin/godot.linuxbsd.editor.x86_64`. To override it, set `GODOT4_BIN` to an executable Godot 4 path. The wrapper exits with a clear error if no executable is present.

## Reusable project defaults

`configs/godot/mobile_3d_project.template.godot` is a tested Godot 4.8 project-settings template. It sets:

- Godot project config version 5 and a 4.8 / GL Compatibility feature marker.
- A 1280 × 720 landscape-friendly viewport baseline.
- Compatibility rendering for broad mobile GPU coverage.
- 3D gravity of 9.8 m/s² and a neutral clear color.

The saved smoke project uses the same renderer and physics settings. Its text scene contains a 3D camera, directional light, environment, meshes/materials, a static floor, and a rigid body. The template was opened by the actual editor in headless mode and parsed successfully.

## Test project and commands

- Project: `projects/godot_smoke_test/`
- Scene: `main.tscn`
- Script: `smoke_test.gd`
- Repeatable import/run helper: `scripts/test_godot_smoke.sh`

The helper first opens the project in headless editor mode to scan/import it, then launches the real main scene headlessly. It checks the scene's 3D mesh/camera resources, programmatic InputMap press/release, gravity, and floor collision. The runtime returns exit code 0 when all assertions pass.

## Boundaries

This is a source-built `4.8.stable.custom_build`, not the official precompiled release binary; the upstream release-asset CDN remains unreachable. No visible Godot editor window, frame capture, GPU renderer output, physical keyboard/touch input, or Android device behavior was verified. In headless mode, scene/render-resource loading is validated, but pixel rendering is not. The source build omits AccessKit and Wayland support due unavailable dependencies; X11, Vulkan, and GLES3 support were compiled but not exercised.
