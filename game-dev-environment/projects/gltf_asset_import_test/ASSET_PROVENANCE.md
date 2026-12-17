# glTF asset import fixtures

This small, reproducible fixture project tests Godot's glTF 2.0 import path. Its assets are copied from the public `lya171280-cmd/GODOT_UNIVERSAL_TOOLKIT` repository at pinned commit `e0c7397aeb7c7bb3da21065b8e3407805ffdad68` (2026-12-11). The upstream repository is an input only; no history or unrelated assets are vendored.

## Photogrammetry model and PBR textures

- Upstream path: `PHOTOREALISTIC_ASSETS/models/props/rock_moss_set_01/`
- Local copy: `assets/polyhaven_rock_moss_set_01/`
- Includes one glTF model, its binary geometry, and the 2K color, normal, and roughness/metallic images referenced by the glTF material.
- The upstream `PHOTOREALISTIC_ASSETS/documentation/PHOTOREALISTIC_REPORT.md` identifies the photogrammetry models as Poly Haven assets under CC0. CC0 1.0: <https://creativecommons.org/publicdomain/zero/1.0/>.
- **Upstream path correction for this test fixture:** the glTF references `textures/rock_moss_set_01_*.jpg`, while the repository stores the image blobs beside the glTF with a `textures_` filename prefix. The test fixture places those same image bytes under the URI paths the glTF declares (removing only the redundant filename prefix); image content is unchanged. The unmodified upstream layout produced missing-texture warnings in Godot.

## Rigged character and animation

- Upstream model: `UNIVERSAL_GAME_ASSETS/characters/animated_characters_protagonists/Models/GLB format/character-medium.glb`
- Upstream animation: `UNIVERSAL_GAME_ASSETS/characters/animated_characters_protagonists/Animations/GLB format/idle.glb`
- Local copy: `assets/kenney_animated_characters/`
- `LICENSE.txt` is copied from the upstream asset directory. Its CRLF line endings and trailing whitespace were normalized to LF for repository hygiene; license text is unchanged. It identifies the Kenney Animated Characters Protagonists asset as CC0 1.0 and says credit to Kenney is optional.
- The model GLB contains one mesh and a 45-joint skin. The separate animation GLB contains the same rig and the `Idle` clip.

The original source paths and the upstream commit are recorded above so the binary fixtures can be checked against that immutable revision. This fixture is separate from any Blender export test: no Blender import/export has yet run in this environment.
