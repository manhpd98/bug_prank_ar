using System;
using UnityEditor;
using UnityEngine;
using UnityEditor.XR.Management;
using UnityEngine.XR.Management;
using UnityEngine.XR.ARCore;

public class XRConfigurator
{
    public static void EnableARCore()
    {
        Debug.Log("Configuring XR Settings for Android...");

        var buildTargetSettings = XRGeneralSettingsPerBuildTarget.XRGeneralSettingsForBuildTarget(BuildTargetGroup.Android);
        if (buildTargetSettings == null)
        {
            Debug.LogError("XRGeneralSettingsPerBuildTarget is null!");
            return;
        }

        var settings = buildTargetSettings.AssignedSettings;
        if (settings == null)
        {
            var newSettings = ScriptableObject.CreateInstance<XRManagerSettings>();
            AssetDatabase.CreateAsset(newSettings, "Assets/XR/XRManagerSettings.asset");
            buildTargetSettings.AssignedSettings = newSettings;
            settings = buildTargetSettings.AssignedSettings;
        }

        bool arcoreExists = false;
        foreach (var loader in settings.activeLoaders) {
            if (loader is ARCoreLoader) arcoreExists = true;
        }

        if (!arcoreExists)
        {
            var loaders = AssetDatabase.FindAssets("t:ARCoreLoader");
            ARCoreLoader arcoreLoader = null;
            if (loaders.Length > 0) {
                arcoreLoader = AssetDatabase.LoadAssetAtPath<ARCoreLoader>(AssetDatabase.GUIDToAssetPath(loaders[0]));
            } else {
                arcoreLoader = ScriptableObject.CreateInstance<ARCoreLoader>();
                AssetDatabase.CreateAsset(arcoreLoader, "Assets/XR/ARCoreLoader.asset");
            }
            settings.TryAddLoader(arcoreLoader);
            Debug.Log("ARCore Loader Added successfully.");
        } else {
            Debug.Log("ARCore Loader already present.");
        }

        settings.InitializeLoaderSync();
        EditorUtility.SetDirty(buildTargetSettings);
        EditorUtility.SetDirty(settings);
        AssetDatabase.SaveAssets();

        Debug.Log("Done Configuring XR Settings.");
    }
}
