# Godot installation report — Phase 2

**Status: Godot 4.8 Standard source build installed and launch-tested; official release-binary download remains blocked.** The engine built from the exact official stable source tag and is available locally. It is a `custom_build`, not the upstream precompiled release binary; that distinction is important for reproducibility.

## Release selection

- Official repository: [godotengine/godot](https://github.com/godotengine/godot)
- Latest stable tag returned by the GitHub Releases API during this phase: `4.8-stable`, published 2026-12-10; not a prerelease.
- Standard (non-Mono) Linux x86_64 release asset selected: `Godot_v4.8-stable_linux.x86_64.zip`.
- API-published asset digest: `sha256:df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893` (metadata only; not compared to binary bytes).
- The binary download redirects to GitHub's release-asset host and still fails in this sandbox with `curl` TLS error 35. No precompiled asset or partial file was retained.

## Installed source-built engine

- Source archive: `https://codeload.github.com/godotengine/godot/tar.gz/refs/tags/4.8-stable`
- The official API tag ref resolves to commit `6b1d9928daae3867beddb1110a99468b4b09cf34`.
- Downloaded archive SHA-256: `74132e9628bb6ca0875109f10db5ac919b7e458b35d532f09e26a3194146021d`.
- Build target: LinuxBSD x86_64 editor, default engine modules, Vulkan and OpenGL/GLES3 enabled; non-Mono Standard configuration.
- Build command: `scons platform=linuxbsd target=editor arch=x86_64 use_llvm=no use_static_cpp=no accesskit=no -j2`.
- Build tools: GCC 12.2.0, Python 3.11.2, SCons 4.11.1, pkgconf 3.0.7.post0, and Python `zstandard` 0.26.0. Build helpers are isolated under the ignored local-tools directory; no system package installation was performed.
- Build completed successfully in 29:06.40. Wayland support was disabled because `wayland-scanner` is unavailable; AccessKit support was explicitly disabled because its SDK is unavailable. X11, Vulkan, and GLES3 were compiled, but there is no display/GPU device exposed for visual verification.
- Binary path (local and ignored by Git): `game-dev-environment/local-tools/godot/source/bin/godot.linuxbsd.editor.x86_64`
- `--version` result: `4.8.stable.custom_build`.
- Binary SHA-256: `6f685666742558d4cee00e723842c2ff309641d452a87034d753c341af3434eb`; size about 150 MB. `ldd` reported no missing shared dependencies.
- No Mono objects were built. The version string and runtime are not the .NET/C# variant.

## Memory-related build adjustment

GCC was killed while compiling Godot's generated 127 MB `doc_translations.gen.cpp`, including with one job. The generated C++ represented a 28,815,166-byte Zstandard payload as over 1.1 million numeric initializer lines. To fit the sandbox limit without dropping translation data, `scripts/prepare_godot_translation_blob.py` extracts the exact bytes to a binary blob, keeps the original size/locale metadata, and embeds the blob with a small assembly `.incbin` source. The resulting object symbol has the expected 28,815,166-byte size. This changes only the generated-data embedding method in the ignored local source tree; no Godot engine code or translation content was removed. The successful build used two jobs after that adjustment.

## Command-line setup

- Use `game-dev-environment/scripts/godot.sh` for the local engine. It resolves the ignored local build by default and honors `GODOT4_BIN` when explicitly set.
- `game-dev-environment/scripts/godot.sh --version` was run successfully.
- `game-dev-environment/scripts/test_godot_smoke.sh` imports and runs the saved smoke project; its current result is recorded in `GODOT_TEST_RESULTS.md`.

The engine binary, source archive, extracted source, and build cache remain local-only under `local-tools/`; reports, helper scripts, configuration templates, and the test project are versioned.
