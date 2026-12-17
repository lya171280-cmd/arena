# System audit — Phase 1

**Audit time:** 2026-12-17 10:37 UTC

**Scope:** The Arena build sandbox and the current repository checkout. This is not an audit of the user's personal computer or an attached Android device.

**Result:** Baseline captured; no packages were installed or system settings changed in Phase 1.

## Checkout

- Repository: `lya171280-cmd/arena`
- Working branch: `arena/e6102289-arena`
- Starting revision: `c78be95081eb2d226f68921118a43e9f7b8949b0`
- At audit time the working tree was clean and the repository contained only its short root README. No pre-existing game project, tool installation, or project assets were present to preserve.
- A separate `game-dev-environment/` workspace has now been prepared; its layout is described in the workspace README.

## Operating system and architecture

| Item | Observed value |
|---|---|
| Distribution | Debian GNU/Linux 12 (bookworm) |
| Kernel | Linux 6.1.158+ |
| Architecture | x86_64 |
| CPU | Intel Xeon Processor @ 2.60 GHz; 2 logical CPUs exposed (`cpuset` 0–1) |
| CPU quota | No finite cgroup quota reported (`cpu.max` is `max 100000`) |
| Process user | `user`, UID 1001 |
| Writable paths checked | `/home/user` and `/usr/local/bin`; `/opt` is not writable |

`sudo` and `apt-get` executables exist, but elevated privileges were not tested. Future steps should prefer user-local/portable installations and must not assume root package installation will work.

## Memory, storage, and graphics

| Resource | Observed value | Development impact |
|---|---:|---|
| RAM visible to Linux | 4,034,452 kB total; 3,772,164 kB available at audit | Small editor/test workloads are reasonable; large scenes, shader compilation, light baking, and concurrent SDK jobs need care. |
| Cgroup memory ceiling | 3,997,061,120 bytes (about 3.72 GiB); 110,256,128 bytes in use at audit | This is the relevant container ceiling; avoid memory-heavy builds. |
| Swap | 0 kB | A memory spike may terminate a process rather than spill to disk. |
| Workspace filesystem | ext4 `/dev/root`; 21,834,924,032 bytes total, 852,865,024 used, 20,696,846,336 available (about 20.7 GB free) | Recheck before downloading an Android SDK, Blender distribution, or large asset pack. Keep SDK caches and generated output out of Git. |
| Display/GPU | `DISPLAY` and `WAYLAND_DISPLAY` unset; `/dev/dri` not present; `nvidia-smi`, `glxinfo`, and `vulkaninfo` not found | No interactive display or GPU-backed rendering path was demonstrated. This does not establish what hardware exists outside the sandbox. Use headless/software-rendering tests when possible and record renderer limitations. |

## Development-tool inventory

| Tool | Audit result |
|---|---|
| Godot / Godot 4 | Not installed (`godot` and `godot4` not found) |
| Blender | Not installed |
| Java / `javac` | Not installed; `JAVA_HOME` unset |
| Android SDK (`adb`, `sdkmanager`) | Not installed; `ANDROID_HOME` and `ANDROID_SDK_ROOT` unset |
| Gradle | Not installed |
| Python | Python 3.11.2 |
| Node.js / npm | Node.js 22.22.3 / npm 10.9.8 |
| Git / GitHub CLI | Git 2.39.5 / `gh` 2.23.0 |
| Native build basics | GCC 12.2.0 and GNU Make 4.3 present |
| Archive/network basics | `tar`, `zip`, `unzip`, `curl` 7.88.1, and `wget` present |
| Other checked tools | `cmake`, `ninja`, `pkg-config`, `clang`, `git-lfs`, Docker, Podman, `xvfb-run`, and `xauth` not found |
| Graphics diagnostics | `ldconfig`, `nvidia-smi`, `glxinfo`, and `vulkaninfo` not found |
| Related system packages | The package database query found no matching Godot, Blender, OpenJDK, Android SDK/ADB, Gradle, Mesa, or Vulkan package names. |

Environment-variable checks recorded only whether Android/Java/Godot variables were set; their values were not printed. All checked variables were unset.

## Audit conclusion

This is a small, headless Linux build sandbox suitable for carefully scoped x86_64 command-line experiments. Godot and Blender need to be installed and tested in later phases. Android development tools are absent. There is no attached device or verified display/GPU path, so an APK can potentially be built and statically validated, but on-device installation/performance cannot be claimed from this audit alone. Vendor download access and disk capacity must be checked again at the time each installation is attempted.
