SFS Android ARMv7 port preparation
==================================

Unity project version: 6000.1.17f1
Android target: ARMv7 (32-bit)
Scripting backend: Mono
Minimum Android API configured by build helper: 23

This ZIP is a Unity project, NOT an APK and NOT an exported Gradle project.
It still contains the decompiled SFS source/assets. Unity Editor must import
the project and generate the Android runtime, native libraries, manifest,
Gradle files, and compiled game data. These generated files cannot safely be
replaced by hand-written placeholder files.

Build helper menu entries (inside Unity Editor):
- SFS Mobile > Prepare Android ARMv7 Settings
- SFS Mobile > Export Android Gradle Project (ARMv7)
- SFS Mobile > Build Android ARMv7 APK

Export workflow:
1. Open with Unity 6000.1.17f1 and wait for import/compilation.
2. Install Android Build Support including SDK, NDK and OpenJDK.
3. Fix any Console compile errors before proceeding.
4. Run SFS Mobile > Export Android Gradle Project (ARMv7).
5. Unity writes a Gradle project to Builds/AndroidGradle.
6. Open that exported folder in Android Studio and build the APK, or use
   SFS Mobile > Build Android ARMv7 APK to let Unity create the APK directly.

Important limitations:
- This environment does not contain Unity Editor or Android Build Support.
- The project has not been compiled, exported, or run on a device here.
- Android Gradle output and APK are therefore NOT included in this ZIP.
- Decompiled source completeness, third-party dependencies and permission to
  redistribute game assets/code must be checked by the project owner.
- The virtual keyboard and mobile input need runtime/device testing.
