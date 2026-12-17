# Godot installation report — Phase 2

**Status: BLOCKED — Godot was not installed.** The official release was identified, but its downloadable binary is served through a GitHub release-asset host that this sandbox could not reach. No engine binary, partial download, or system installation was retained. No successful installation is claimed.

## Official release identified

- Repository: [godotengine/godot](https://github.com/godotengine/godot)
- Latest release returned by the official GitHub Releases API at audit time: **4.8-stable**
- Published: 2026-12-10 19:16:23 UTC
- Prerelease: `false`
- Required Standard (non-.NET) Linux x86_64 asset: `Godot_v4.8-stable_linux.x86_64.zip`
- Asset size reported by the API: 66,987,858 bytes
- Release page: <https://github.com/godotengine/godot/releases/tag/4.8-stable>
- Official API asset digest metadata: `sha256:df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893`

The selected asset name is the standard build; the separate `_mono_` asset was not selected. The digest is metadata from the release API, not a checksum verified against downloaded bytes.

## Installation attempt and result

1. Queried `https://api.github.com/repos/godotengine/godot/releases/latest`; the API returned the stable release and asset metadata successfully.
2. Probed the official release URL. GitHub returned a redirect to its release-asset delivery host.
3. Queried the GitHub asset API with `Accept: application/octet-stream`; it returned HTTP 302 to `release-assets.githubusercontent.com`.
4. Retried the official asset download twice. The TLS connection to the release-asset host failed with `curl` error 35 (`SSL_ERROR_SYSCALL`).
5. Removed any failed/partial destination. The local `godot` command remains absent; no files were installed and no system configuration was changed.

## Blocker and recovery condition

The sandbox currently cannot reach the official binary delivery host, even though GitHub API metadata is reachable. A checksum-verifiable download of the official asset, or an approved network path to the official GitHub release-asset host, is needed before installation. No third-party mirror or unverified substitute was used. Phase 2 remains incomplete until the official binary is obtainable and verified.
