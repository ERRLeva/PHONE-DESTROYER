# PHONE DESTROYER

[![Godot CI](https://github.com/ERRLeva/PHONE-DESTROYER/actions/workflows/godot-ci.yml/badge.svg)](https://github.com/ERRLeva/PHONE-DESTROYER/actions/workflows/godot-ci.yml)

A 3D smartphone simulation game for Android, developed with **Godot 4**.

## Current development

The project has moved from the initial Unity experiment to Godot. The current prototype contains a generated apartment interior, first-person movement, a smartphone rigid body, and pickup/release/throw gameplay interactions.

**Engine:** Godot 4.7.2 stable  
**Language:** GDScript  
**Renderer:** Compatibility (mobile-friendly starting point)  
**Target:** Android

## Current milestone

- [x] Godot project foundation
- [x] Apartment blockout and lighting
- [x] First-person camera and touch look/movement
- [x] Prototype 3D smartphone
- [x] Pickup, release and game-only throw
- [x] GitHub Actions headless validation
- [ ] Automated Godot scene validation passes
- [ ] Android debug APK export passes
- [ ] Android emulator installation and launch test passes
- [ ] Real-device visual/gameplay check

## Controls

- Desktop: WASD to move, mouse to look.
- Touch: left side drag to move, right side drag to look.
- On-screen buttons: pick up, release, throw.

## Build and checks

The GitHub Actions workflow downloads the official Godot 4.7.2 stable editor, imports project resources, and runs a scene smoke test. A separate job exports a debug APK, then an Android emulator job installs and launches it. A successful emulator check still does not replace a visual test on a physical device.

## Repository layout

- `Scenes/` — Godot scenes
- `Scripts/` — GDScript gameplay
- `Docs/` — design and roadmap
- `.github/workflows/` — automated validation and build jobs

No third-party game assets are required for the initial prototype; the first room and phone are generated from primitive meshes.

## License

No open-source license has been selected. All rights to the project remain with its owner unless a license is added.
