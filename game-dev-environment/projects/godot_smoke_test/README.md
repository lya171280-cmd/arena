# Godot 4.8 smoke test

This small 3D project is used to exercise Godot's headless project import, scene loading, GDScript execution, programmatic InputMap state, and 3D gravity/collision. The scene includes a camera, light, environment, floor mesh/material, a rigid sphere, and a visible test mesh.

Run the repeatable test from the repository root:

```sh
game-dev-environment/scripts/test_godot_smoke.sh
```

The project is configured for Godot 4.8 and the Compatibility renderer. In this headless sandbox the test confirms that render-related nodes/resources load, but it does **not** produce or validate a rendered frame. Physical keyboard/touch input and GPU/visual output require an interactive display/device and remain separate checks.
