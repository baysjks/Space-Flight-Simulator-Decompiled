#if UNITY_EDITOR
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEditor.Build;
using UnityEngine;

/// <summary>
/// Build helpers for the SFS Android ARMv7 port.
/// Unity must have Android Build Support (SDK, NDK and OpenJDK) installed.
/// </summary>
public static class SFSAndroidBuild
{
    private const string PackageId = "com.sfs.mobileport";
    private const string ApkPath = "Builds/SpaceFlightSimulator-ARMv7.apk";
    private const string GradlePath = "Builds/AndroidGradle";
    private const string AndroidIconPath = "Assets/Resources/app icons/Icon 2.png";

    [MenuItem("SFS Mobile/Prepare Android ARMv7 Settings")]
    public static void PrepareAndroidSettings()
    {
        if (!EditorUserBuildSettings.SwitchActiveBuildTarget(BuildTargetGroup.Android, BuildTarget.Android))
        {
            Debug.LogError("Cannot switch to Android. Install Android Build Support, SDK, NDK and OpenJDK in Unity Hub.");
            return;
        }

        ConfigureAndroidPlayer();
        Debug.Log("SFS Android settings prepared: ARMv7 / Mono / landscape / " + PackageId);
    }

    [MenuItem("SFS Mobile/Export Android Gradle Project (ARMv7)")]
    public static void ExportAndroidGradle()
    {
        if (!EditorUserBuildSettings.SwitchActiveBuildTarget(BuildTargetGroup.Android, BuildTarget.Android))
        {
            Debug.LogError("Cannot switch to Android. Install Android Build Support, SDK, NDK and OpenJDK in Unity Hub.");
            return;
        }

        ConfigureAndroidPlayer();
        string[] scenes = GetEnabledScenes();
        if (scenes.Length == 0)
        {
            Debug.LogError("No enabled scenes found in Build Settings.");
            return;
        }

        if (Directory.Exists(GradlePath))
            Directory.Delete(GradlePath, true);
        Directory.CreateDirectory("Builds");

        BuildPlayerOptions options = new BuildPlayerOptions
        {
            scenes = scenes,
            locationPathName = GradlePath,
            target = BuildTarget.Android,
            options = BuildOptions.AcceptExternalModificationsToPlayer
        };

        BuildReport report = BuildPipeline.BuildPlayer(options);
        if (report.summary.result == BuildResult.Succeeded)
            Debug.Log("Android Gradle project exported to: " + Path.GetFullPath(GradlePath) + ". Open that folder in Android Studio and build an APK.");
        else
            Debug.LogError("Gradle export failed: " + report.summary.result + ". Check the first Console error.");
    }

    // Batch/CI entry: -executeMethod SFSAndroidBuild.BuildArmv7ApkCI
    public static void BuildArmv7ApkCI()
    {
        BuildAndroidArmv7();
        if (!File.Exists(ApkPath)) EditorApplication.Exit(1);
    }

    [MenuItem("SFS Mobile/Build Android ARMv7 APK")]
    public static void BuildAndroidArmv7()
    {
        if (!EditorUserBuildSettings.SwitchActiveBuildTarget(BuildTargetGroup.Android, BuildTarget.Android))
        {
            Debug.LogError("Cannot switch to Android. Install Android Build Support, SDK, NDK and OpenJDK in Unity Hub.");
            return;
        }

        ConfigureAndroidPlayer();
        string[] scenes = GetEnabledScenes();
        if (scenes.Length == 0)
        {
            Debug.LogError("No enabled scenes found in Build Settings.");
            return;
        }

        Directory.CreateDirectory("Builds");
        BuildPlayerOptions options = new BuildPlayerOptions
        {
            scenes = scenes,
            locationPathName = ApkPath,
            target = BuildTarget.Android,
            options = BuildOptions.Development
        };

        BuildReport report = BuildPipeline.BuildPlayer(options);
        if (report.summary.result == BuildResult.Succeeded)
            Debug.Log("SFS ARMv7 APK created: " + options.locationPathName + " (" + report.summary.totalSize + " bytes)");
        else
            Debug.LogError("Android APK build failed: " + report.summary.result + ". Check the first Console error.");
    }

    private static void ConfigureAndroidPlayer()
    {
        PlayerSettings.SetApplicationIdentifier(NamedBuildTarget.Android, PackageId);
        PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeRight;
        PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARMv7;
        PlayerSettings.SetScriptingBackend(NamedBuildTarget.Android, ScriptingImplementation.Mono2x);
        PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel23;

        // Use the game's second bundled icon for the Android launcher icon.
        Texture2D appIcon = AssetDatabase.LoadAssetAtPath<Texture2D>(AndroidIconPath);
        if (appIcon != null)
            PlayerSettings.SetIcons(NamedBuildTarget.Android, new[] { appIcon }, IconKind.Any);
        else
            Debug.LogWarning("SFS app icon not found: " + AndroidIconPath);
    }

    private static string[] GetEnabledScenes()
    {
        return EditorBuildSettings.scenes
            .Where(scene => scene.enabled && File.Exists(scene.path))
            .Select(scene => scene.path)
            .ToArray();
    }
}
#endif
