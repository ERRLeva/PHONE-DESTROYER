# Android APK build

The repository contains a Unity Android build workflow. GitHub Actions cannot use a Unity Editor license automatically.

## One-time Unity license setup

1. Activate Unity Personal in Unity Hub on a computer with Unity installed.
2. Obtain the license file according to Unity's official license activation instructions.
3. In this GitHub repository, open **Settings → Secrets and variables → Actions**.
4. Create a repository secret named `UNITY_LICENSE` and paste the license file contents into it.
5. Run **Actions → Build PHONE DESTROYER Android APK → Run workflow**.

Do not commit license files, passwords, signing keys, or other secrets into the repository.

## Output

A successful workflow uploads an artifact named `PHONE-DESTROYER-Android-APK`, containing:

`PHONE-DESTROYER.apk`

The first build is a development prototype. It must still be installed and tested on a real Android device before it can be called verified.

## Local editor setup

Use Unity Editor **6000.3.29f1 (Unity 6.3 LTS)** with the Android Build Support module, including Android SDK & NDK Tools and OpenJDK.

Open the project folder in Unity Hub. Use **PHONE DESTROYER → Generate Prototype Scene** if the prototype scene needs to be regenerated.
