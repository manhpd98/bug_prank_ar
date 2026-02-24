using UnityEngine;
using UnityEditor;
using UnityEditor.SceneManagement;
using System.Collections.Generic;
using System.IO;

public class AssetAutoSetup : EditorWindow
{
    [MenuItem("Bug Prank/Auto Setup Assets")]
    public static void Setup()
    {
        string modelsPath = "Assets/Models/Bugs";
        string prefabsPath = "Assets/Prefabs";

        if (!AssetDatabase.IsValidFolder(prefabsPath))
        {
            AssetDatabase.CreateFolder("Assets", "Prefabs");
        }

        string[] models = Directory.GetFiles(modelsPath, "*.*", SearchOption.TopDirectoryOnly);
        foreach (string modelPath in models)
        {
            if (modelPath.EndsWith(".meta")) continue;

            string fileName = Path.GetFileNameWithoutExtension(modelPath);
            string prefabPath = $"{prefabsPath}/{fileName}.prefab";

            GameObject modelAsset = AssetDatabase.LoadAssetAtPath<GameObject>(modelPath);
            if (modelAsset == null) continue;

            // Create prefab
            GameObject instance = (GameObject)PrefabUtility.InstantiatePrefab(modelAsset);
            
            // Add BugBehavior if missing
            if (instance.GetComponent<BugBehavior>() == null)
            {
                instance.AddComponent<BugBehavior>();
            }

            // Save prefab
            PrefabUtility.SaveAsPrefabAsset(instance, prefabPath);
            GameObject.DestroyImmediate(instance);
            
            Debug.Log($"[Bug Prank] Created Prefab for: {fileName}");
        }

        AssetDatabase.SaveAssets();
        AssetDatabase.Refresh();

        // Assign to Controller in Scene
        AssignPrefabsToController();
    }

    private static void AssignPrefabsToController()
    {
        BugARController controller = GameObject.FindFirstObjectByType<BugARController>();
        if (controller == null)
        {
            Debug.LogWarning("[Bug Prank] Could not find BugARController in current scene.");
            return;
        }

        string prefabsPath = "Assets/Prefabs";
        string[] prefabs = Directory.GetFiles(prefabsPath, "*.prefab");

        foreach (string path in prefabs)
        {
            string name = Path.GetFileNameWithoutExtension(path).ToLower();
            GameObject prefab = AssetDatabase.LoadAssetAtPath<GameObject>(path);

            if (name.Contains("spider")) controller.spiderPrefab = prefab;
            else if (name.Contains("cockroach")) controller.cockroachPrefab = prefab;
            else if (name.Contains("beetle")) controller.beetlePrefab = prefab;
            else if (name.Contains("ladybug")) controller.ladybugPrefab = prefab;
            else if (name.Contains("bee")) controller.beePrefab = prefab;
            else if (name.Contains("scorpion")) controller.scorpionPrefab = prefab;
            else if (name.Contains("centipede")) controller.centipedePrefab = prefab;
            else if (name.Contains("ant")) controller.antPrefab = prefab;
        }

        EditorSceneManager.MarkSceneDirty(EditorSceneManager.GetActiveScene());
        Debug.Log("[Bug Prank] Prefabs assigned to BugARController successfully!");
    }
}
