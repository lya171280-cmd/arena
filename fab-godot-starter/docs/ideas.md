# App ideas using the FAB vault

This starter is intentionally small: a 3D model viewer/showcase that proves the
pipeline works (GitHub assets -> Godot import -> Android APK). From here, these
are the best next directions:

1. **3D Asset Vault browser (recommended first app)**
   - Use `MANIFEST/godot_ranked.json` as the catalog.
   - Show thumbnails, title, formats, and tier (1/2/3).
   - Add search/filter by format (`fbx`, `gltf`, `blender`) and by tier.
   - This is the most direct use of your existing vault and manifest.

2. **Low-poly character arena**
   - Use Warrior/Rogue/Survival characters from `FAB_FREE_local/characters`.
   - Add rocks/vegetation from `FAB_FREE_local/rocks_env` and `vegetation` after
     extracting the relevant ZIPs.
   - Add simple touch joystick movement and camera orbit.

3. **Medieval loadout viewer**
   - Use Viking axe, weapons pack, backpack, armor/clothing assets from the vault.
   - Let the user swap weapons and armor on a character mannequin.
   - Good for testing many FBX/GLB imports on Android.

4. **Godot-ready asset converter/checker**
   - A desktop tool (not APK) that reads `inventory.jsonl`, finds assets with
     Godot formats, downloads selected files, and reports import errors.
   - This saves time before building games.

Recommendation: ship idea 1 as the first APK. It is useful immediately, uses the
manifest you already have, and avoids needing to reassemble split ZIP archives.
