#if UNITY_EDITOR
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEditor.Build;
using UnityEngine;

public static class SFSAndroidBuild
{
    [MenuItem("SFS Mobile/Configure Android ARMv7 (32-bit)")]
    public static void ConfigureAndroid()
    {
        EditorUserBuildSettings.SwitchActiveBuildTarget(BuildTargetGroup.Android, BuildTarget.Android);
        PlayerSettings.SetScriptingBackend(NamedBuildTarget.Android, ScriptingImplementation.Mono2x);
        PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARMv7;
        PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
        PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel23;
        Debug.Log("SFS Mobile configured for Android ARMv7 / Mono / Landscape.");
    }

    // Entry point for batch/CI builds: -executeMethod SFSAndroidBuild.BuildArmv7ApkCI
    public static void BuildArmv7ApkCI()
    {
        BuildArmv7Apk();
        if (!File.Exists(Path.Combine("Build", "SFS-Android-ARMv7.apk"))) EditorApplication.Exit(1);
    }

    [MenuItem("SFS Mobile/Build ARMv7 APK")]
    public static void BuildArmv7Apk()
    {
        ConfigureAndroid();
        string[] scenes = EditorBuildSettings.scenes.Where(s => s.enabled).Select(s => s.path).ToArray();
        if (scenes.Length == 0)
        {
            Debug.LogError("No enabled scenes found in Build Settings.");
            return;
        }
        Directory.CreateDirectory("Build");
        BuildPlayerOptions options = new BuildPlayerOptions
        {
            scenes = scenes,
            locationPathName = Path.Combine("Build", "SFS-Android-ARMv7.apk"),
            target = BuildTarget.Android,
            options = BuildOptions.None
        };
        BuildReport report = BuildPipeline.BuildPlayer(options);
        if (report.summary.result == BuildResult.Succeeded)
            Debug.Log("SFS ARMv7 APK created: " + options.locationPathName);
        else
            Debug.LogError("SFS ARMv7 build failed: " + report.summary.result + " (" + report.summary.totalErrors + " errors)");
    }
}
#endif
