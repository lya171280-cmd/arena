# Asset-source access report — Phase 3

**Status: one source available and used; the second user-specified repository is blocked.**

**Date:** 2026-12-17.

## `GODOT_UNIVERSAL_TOOLKIT` — accessible

- Public repository: <https://github.com/lya171280-cmd/GODOT_UNIVERSAL_TOOLKIT>
- Default branch at inspection: `main`; pinned commit: `e0c7397aeb7c7bb3da21065b8e3407805ffdad68`.
- GitHub tree metadata reported 18,932 blobs and no truncation. A shallow, no-checkout clone was obtained locally; only the selected licensed assets and their required sidecar textures/licenses were copied into the test project.
- The Poly Haven rock-moss asset and Kenney rigged character/idle animation were imported by Godot 4.8 and passed the focused resource checks documented in `GLTF_ASSET_TEST_RESULTS.md`.

## `FAB_ASSETS_VAULT` — HTTP 403; contents not inspected

Attempts from this sandbox:

- GitHub repository API returned HTTP 403.
- `git ls-remote https://github.com/lya171280-cmd/FAB_ASSETS_VAULT.git HEAD` returned HTTP 403 with `Write access to repository not granted`.
- The authenticated Arena `gh api` request returned HTTP 403 `Resource not accessible by integration`; `gh repo view` likewise could not read repository metadata through the current integration.

No repository tree, file, asset, or license from `FAB_ASSETS_VAULT` was downloaded or tested. These errors do not establish whether the repository is public or private; the current connection simply did not provide readable access. No credentials were requested or exposed.

### Follow-up access probes

After the initial checkpoint, retried `git ls-remote` (still HTTP 403), requested codeload tarballs for both `main` and `master` (both HTTP 404), and searched GitHub's public repository index for the exact name (no matching repository result). These alternate routes yielded no repository contents and do not establish its visibility/default branch.

## Required to resume

Make `FAB_ASSETS_VAULT` publicly readable or grant the current Arena GitHub integration read access to it, then inspect the repository's actual asset paths and licenses before selecting anything. Do not assume assets or licenses based on the repository name. Phase 3 remains blocked until this source requirement and the Blender runtime/test requirement are resolved.
