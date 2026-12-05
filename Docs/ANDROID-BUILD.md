# Android build

The repository uses Godot **4.7.2 stable** and GitHub Actions for automated checks and Android debug APK exports.

The Android export workflow installs the required Java and Android SDK components, downloads the matching official Godot export templates, and exports the project using the checked-in Android preset.

## Output

A successful build uploads an artifact named `PHONE-DESTROYER-Android-APK` containing:

`PHONE-DESTROYER.apk`

The APK is a debug build for testing. A green GitHub Actions check confirms that the export completed and the artifact was uploaded; it does not prove installation or gameplay on a physical Android device.

## Toolchain

- Godot 4.7.2 stable
- OpenJDK 17
- Android SDK Platform 35
- Android Build Tools 35.0.1
- Android NDK 28.1.13356709
- CMake 3.10.2.4988404

These SDK versions follow the Godot 4.7 Android export documentation.
