# Blender setup report — Phase 3

**Status: BLOCKED — the Blender Python module package is present, but Blender cannot initialize in this sandbox. No Blender-to-glTF import/export was run.**

**Date:** 2026-12-17

**Platform:** Debian 12, x86_64, Python 3.11.2; headless, two CPUs, 4 GB cgroup memory ceiling.

## Distribution selection and integrity

- PyPI metadata for the newest `bpy` release, 5.3.1, requires `Python ==3.13.*`; the system interpreter is Python 3.11.2.
- Selected the Blender Foundation `bpy` 5.0.1 CPython 3.11 manylinux x86_64 wheel, the newest compatible wheel found for this interpreter: `bpy-5.0.1-cp311-cp311-manylinux_2_28_x86_64.whl`, 374,257,847 bytes.
- Published SHA-256 from PyPI: `79c6e421f53ea24a5961d86eefb8141798eee708682415eb4f5a952c2abdeb8b`. The downloaded wheel's SHA-256 matched before installation.
- Created an isolated, Git-ignored venv at `game-dev-environment/local-tools/blender/venv/`; `pip show bpy` confirms version 5.0.1 is installed. The venv occupies about 964 MB. The install log and probe output are retained under ignored `local-tools/blender/`.

## Runtime probe — failed

Command executed:

```sh
game-dev-environment/local-tools/blender/venv/bin/python -c 'import bpy; print(bpy.app.version_string); print(bpy.app.background)'
```

Exit status: **1**. The exact import error is:

```text
ImportError: libXrender.so.1: cannot open shared object file: No such file or directory
```

`ldd` on `site-packages/bpy/__init__.so` also reports these direct shared-library dependencies as missing:

- `libXrender.so.1`
- `libXfixes.so.3`
- `libXi.so.6`
- `libxkbcommon.so.0`
- `libSM.so.6`
- `libICE.so.6`
- `libGL.so.1`

The Debian package `libxrender1` is not installed; no cached `.deb` or apt candidate was available in the current package index. No system package was installed. The sandbox's allowed network hosts do not include Debian package mirrors, so no unapproved mirror was contacted. These are at least the direct missing SONAMEs reported by the current `ldd`; the dependency closure should be rechecked after any approved installation.

This PyPI wheel is a Python module, not the interactive Blender desktop application. Because importing `bpy` fails before Blender initializes, no Blender version/runtime result, glTF operator availability, UI, model import, material/texture preservation, skeleton/animation, scale, or Blender export has been verified. Do not treat the package installation alone as a completed Blender setup.

## Follow-up feasibility check

A local source-build fallback was not attempted. System `gcc` and `make` are present, but `autoconf`, `automake`, `aclocal`, `libtoolize`, `cmake`, `meson`, and `ninja` are not on `PATH`, and the checked X11 extension, xkbcommon, and OpenGL development headers are absent. The Godot build venv contains `pkgconf`, but there is no system `pkg-config`/`pkgconf`. Bootstrapping a source toolchain and seven runtime libraries would be a separate, substantial build rather than a preinstalled dependency fix; it remains unverified. No additional packages or system changes were made.

## Required to resume

Provide an approved way to install the missing Debian runtime libraries (at minimum packages corresponding to `libxrender1`, `libxfixes3`, `libxi6`, `libxkbcommon0`, `libsm6`, `libice6`, and `libgl1`) or another trusted Blender distribution whose runtime dependencies are available. Then rerun the import probe and a real Blender-to-glTF round trip. The actual model/material/texture, skeleton/animation, and scale test remains a hard acceptance item; no Blender test was skipped or claimed as successful.
