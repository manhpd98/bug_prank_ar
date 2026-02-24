using System.IO;
using UnityEditor;
using UnityEngine;

/// <summary>
/// Called via Unity -batchmode -executeMethod BuildScript.ExportAndroid
/// Exports the Unity project as an Android Library into the Flutter project.
/// </summary>
public class BuildScript
{
    public static void ExportAndroid()
    {
        Debug.Log("[BugzAR BuildScript] Starting Android Library export...");

        // Hardcoded path to the Flutter project's android folder
        string exportPath = "/Users/ducmanh/.gemini/antigravity/scratch/bug_prank_ar/android/unityLibrary";

        Debug.Log("[BugzAR BuildScript] Export path: " + exportPath);

        // Ensure output dir exists
        if (System.IO.Directory.Exists(exportPath))
            System.IO.Directory.Delete(exportPath, recursive: true);
        System.IO.Directory.CreateDirectory(exportPath);

        // Player settings
        PlayerSettings.companyName = "BugPrank";
        PlayerSettings.productName = "Bugzz AR";
        PlayerSettings.applicationIdentifier = "com.bugprank.bug_prank_ar";
        PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel26;
        PlayerSettings.Android.targetSdkVersion = AndroidSdkVersions.AndroidApiLevel34;
        PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android, ScriptingImplementation.IL2CPP);
        PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64 | AndroidArchitecture.ARMv7;
        PlayerSettings.Android.ARCoreEnabled = true;
        PlayerSettings.defaultInterfaceOrientation = UIOrientation.Portrait;
        
        // CRITICAL: Export as a Gradle project for Flutter integration
        EditorUserBuildSettings.exportAsGoogleAndroidProject = true;
        EditorUserBuildSettings.androidBuildType = AndroidBuildType.Release;
        EditorUserBuildSettings.androidBuildSystem = AndroidBuildSystem.Gradle;
        
        // Clean up Temp directories that might cause "Cannot move asset" errors
        if (Directory.Exists("Assets/XR/Temp")) Directory.Delete("Assets/XR/Temp", true);

        var buildOptions = new BuildPlayerOptions
        {
            scenes = new[] { "Assets/Scenes/ARScene.unity" },
            locationPathName = exportPath,
            target = BuildTarget.Android,
            options = BuildOptions.None
        };

        var report = BuildPipeline.BuildPlayer(buildOptions);

        if (report.summary.result == UnityEditor.Build.Reporting.BuildResult.Succeeded)
        {
            Debug.Log("[BugzAR BuildScript] ✅ Android Library exported to: " + exportPath);
        }
        else
        {
            Debug.LogError("[BugzAR BuildScript] ❌ Build failed: " + report.summary.result);
        }
    }
}
