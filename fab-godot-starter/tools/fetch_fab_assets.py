#!/usr/bin/env python3
"""Download selected Godot-ready assets from FAB_ASSETS_VAULT.

Requires GitHub CLI (`gh`) authenticated as the vault owner, because the
vault is a personal asset backup. The script uses the GitHub Contents API
with the raw media type, which works for the direct FBX/GLB/OBJ files used
by this starter project.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

REPO = "lya171280-cmd/FAB_ASSETS_VAULT"
PROJECT_ROOT = Path(__file__).resolve().parents[1]
ASSET_DIR = PROJECT_ROOT / "assets" / "fab"

ASSETS = [
    # repo path, local filename
    ("FAB_FREE_local/characters/Warrior__fbx.fbx", "warrior.fbx"),
    ("FAB_FREE_local/characters/Rogue_Character_Model__fbx.fbx", "rogue.fbx"),
    ("FAB_FREE_local/weapons/Viking_Battle_Axe__converted-files.glb", "viking_axe.glb"),
    # Optional small direct assets you can uncomment after checking sizes/licenses:
    # ("FAB_FREE_local/characters/Survival_Character__fbx.fbx", "survival.fbx"),
    # ("FAB_FREE_local/characters/Free_Medieval_Assassin_Girl__fbx.fbx", "assassin.fbx"),
    # ("test/probe.obj", "backpack.obj"),
]


def download(repo_path: str, out_path: Path) -> None:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    print(f"Downloading {repo_path} -> {out_path}")
    with out_path.open("wb") as f:
        subprocess.run(
            [
                "gh",
                "api",
                "-H",
                "Accept: application/vnd.github.raw",
                f"repos/{REPO}/contents/{repo_path}",
            ],
            stdout=f,
            check=True,
        )


def main() -> int:
    ASSET_DIR.mkdir(parents=True, exist_ok=True)
    for repo_path, filename in ASSETS:
        download(repo_path, ASSET_DIR / filename)
    print("Done. Open the project in Godot once so FBX/GLB files are imported.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
