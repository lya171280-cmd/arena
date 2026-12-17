# Godot configuration — Phase 2

**Status: NOT APPLIED.** Godot could not be downloaded, so there is no editor installation, command-line wrapper, test project, or engine-validated project configuration in this checkpoint.

## Intended configuration after the official binary is available

- Use the latest stable **Godot 4 Standard** build for Linux x86_64; do not use the Mono/.NET asset.
- Keep the engine distribution under the ignored, user-local path `game-dev-environment/local-tools/godot/`; avoid a system-wide symlink or modifying shell startup files.
- Add a repository-local launcher only after checking the extracted binary's `--version` and editor/command-line behavior. The launcher should resolve paths relative to this workspace and fail clearly if the engine is missing.
- Keep runnable smoke tests in `game-dev-environment/projects/`, shared, engine-validated settings in `game-dev-environment/configs/godot/`, and generated `.godot/` state out of Git.
- Choose renderer, mobile orientation, input actions, physics settings, and export defaults in a real Godot project and validate them on the engine version in use. Do not copy untested settings into a template or imply they were applied here.

## Current state

- `godot` and `godot4` are not present on `PATH`.
- `GODOT4_BIN` was unset in the Phase 1 audit and remains unset.
- `configs/godot/` contains only its workspace marker; no unvalidated `project.godot` or editor configuration has been added.
- No real test project was created because there was no Godot executable with which to import, run, and validate it.

## Configuration gate

When the official release is reachable, verify the downloaded SHA-256 against the release API digest, extract it locally, run `--version`, launch its editor/headless modes, then create a small 3D mobile-oriented project and record the exact tested settings. Until then, this document is a record of deferred work, not a claim of configuration success.
