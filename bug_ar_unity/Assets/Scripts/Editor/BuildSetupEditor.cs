using System.IO;
using UnityEditor;
using UnityEditor.Build;
using UnityEngine;
using UnityEngine.XR.ARFoundation;

/// <summary>
/// Editor automation script: sets all build settings needed for the AR project
/// Run via Tools > BugzARSetup > Configure Build Settings
/// </summary>
public class BuildSetupEditor : EditorWindow
{
    [MenuItem("Tools/BugzAR/Configure Build Settings")]
    public static void Configure()
    {
        Debug.Log("[BugzAR] Configuring build settings...");

        // Switch to Android
        EditorUserBuildSettings.SwitchActiveBuildTarget(
            BuildTargetGroup.Android, BuildTarget.Android);

        // Player settings
        PlayerSettings.companyName = "BugPrank";
        PlayerSettings.productName = "Bugzz AR";
        PlayerSettings.applicationIdentifier = "com.bugprank.bug_prank_ar";
        PlayerSettings.bundleVersion = "1.0.0";
        PlayerSettings.Android.bundleVersionCode = 1;

        // Android settings
        PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel26;
        PlayerSettings.Android.targetSdkVersion = AndroidSdkVersions.AndroidApiLevel34;
        PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android, ScriptingImplementation.IL2CPP);
        PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64 | AndroidArchitecture.ARMv7;

        // Screen orientation - portrait only
        PlayerSettings.defaultInterfaceOrientation = UIOrientation.Portrait;
        PlayerSettings.allowedAutorotateToPortrait = true;
        PlayerSettings.allowedAutorotateToPortraitUpsideDown = false;
        PlayerSettings.allowedAutorotateToLandscapeLeft = false;
        PlayerSettings.allowedAutorotateToLandscapeRight = false;

        // Graphics - URP
        PlayerSettings.colorSpace = ColorSpace.Linear;

        // ARCore
        PlayerSettings.Android.ARCoreEnabled = true;

        // Splash screen off
        PlayerSettings.SplashScreen.show = false;

        Debug.Log("[BugzAR] ✅ Build settings configured!");
        EditorUtility.DisplayDialog("BugzAR Setup",
            "✅ Build settings configured!\n\n" +
            "Next: File > Build Settings > Export Project\n" +
            "Export to: flutter_project/android/unityLibrary/",
            "OK");
    }

    [MenuItem("Tools/BugzAR/Export Android Library")]
    public static void ExportAndroid()
    {
        // Set export path to Flutter project
        string exportPath = Path.GetFullPath(
            Application.dataPath + "/../../../../android/unityLibrary");

        BuildPlayerOptions buildOptions = new BuildPlayerOptions
        {
            scenes = new[] { "Assets/Scenes/ARScene.unity" },
            locationPathName = exportPath,
            target = BuildTarget.Android,
            options = BuildOptions.AcceptExternalModificationsToPlayer
        };

        Debug.Log($"[BugzAR] Exporting Android Library to: {exportPath}");
        BuildPipeline.BuildPlayer(buildOptions);
        Debug.Log("[BugzAR] ✅ Android Library exported!");
    }
}
