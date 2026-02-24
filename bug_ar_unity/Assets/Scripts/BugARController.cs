using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.XR.ARFoundation;
using UnityEngine.XR.ARSubsystems;

/// <summary>
/// Main AR controller — receives messages from Flutter and manages bugs on face.
/// Updated for AR Foundation 6.0 (Unity 6).
/// </summary>
public class BugARController : MonoBehaviour
{
    [Header("Bug Prefabs")]
    public GameObject spiderPrefab;
    public GameObject cockroachPrefab;
    public GameObject beetlePrefab;
    public GameObject ladybugPrefab;
    public GameObject beePrefab;
    public GameObject scorpionPrefab;
    public GameObject centipedePrefab;
    public GameObject antPrefab;

    [Header("AR Components")]
    public ARFaceManager faceManager;
    public Camera arCamera;

    [Header("Settings")]
    public int bugCount = 1;
    public string crawlMode = "crawl"; // "crawl" | "static" | "attack"

    private readonly List<GameObject> _activeBugs = new();
    private string _currentBugType = "spider";

    void Start()
    {
        if (faceManager == null)
            faceManager = UnityEngine.Object.FindFirstObjectByType<ARFaceManager>();

        // AR Foundation 6.0: use trackablesChanged instead of facesChanged
        faceManager.trackablesChanged.AddListener(OnTrackablesChanged);
        StartCoroutine(NotifyReady());
    }

    IEnumerator NotifyReady()
    {
        yield return new WaitForSeconds(0.5f);
        FlutterBridge.Send("unityReady");
    }

    void OnDestroy()
    {
        if (faceManager != null)
            faceManager.trackablesChanged.RemoveListener(OnTrackablesChanged);
    }

    // ─── Messages FROM Flutter ─────────────────────────────────

    public void SelectBug(string bugType)
    {
        _currentBugType = bugType;
        ClearAllBugs();
    }

    public void SetBugCount(string countStr)
    {
        if (int.TryParse(countStr, out int count))
        {
            bugCount = Mathf.Clamp(count, 1, 5);
            RefreshBugsOnFace();
        }
    }

    public void SetCrawlMode(string mode)
    {
        crawlMode = mode;
        foreach (var bug in _activeBugs)
        {
            var behavior = bug.GetComponent<BugBehavior>();
            if (behavior != null) behavior.SetMode(mode);
        }
    }

    public void TriggerAttack(string _)
    {
        StartCoroutine(AttackSequence());
    }

    public void TakeScreenshot(string _)
    {
        StartCoroutine(CaptureScreenshot());
    }

    public void StartRecord(string _)
    {
        var recorder = GetComponent<ScreenRecorder>();
        if (recorder != null) recorder.StartRecording();
    }

    public void StopRecord(string _)
    {
        var recorder = GetComponent<ScreenRecorder>();
        if (recorder != null) recorder.StopRecording();
    }

    // ─── AR Foundation 6 Face Tracking ─────────────────────────

    void OnTrackablesChanged(ARTrackablesChangedEventArgs<ARFace> args)
    {
        bool hasFace = faceManager.trackables.count > 0;
        FlutterBridge.Send("faceDetected:" + hasFace.ToString().ToLower());

        foreach (var face in args.added) SpawnBugsOnFace(face);
        foreach (var face in args.removed) ClearAllBugs();
    }

    void SpawnBugsOnFace(ARFace face)
    {
        var prefab = GetPrefabForType(_currentBugType);
        if (prefab == null) return;

        for (int i = 0; i < bugCount; i++)
        {
            var bug = Instantiate(prefab);
            var behavior = bug.GetComponent<BugBehavior>();
            if (behavior != null)
            {
                behavior.targetFace = face;
                behavior.SetMode(crawlMode);
                behavior.anchorIndex = i;
            }
            _activeBugs.Add(bug);
        }
    }

    void ClearAllBugs()
    {
        foreach (var bug in _activeBugs)
            if (bug != null) Destroy(bug);
        _activeBugs.Clear();
    }

    void RefreshBugsOnFace()
    {
        ClearAllBugs();
        foreach (var face in faceManager.trackables)
            SpawnBugsOnFace(face);
    }

    IEnumerator AttackSequence()
    {
        int prevCount = bugCount;
        bugCount = 5;
        crawlMode = "attack";
        RefreshBugsOnFace();
        yield return new WaitForSeconds(4f);
        bugCount = prevCount;
        crawlMode = "crawl";
        RefreshBugsOnFace();
    }

    IEnumerator CaptureScreenshot()
    {
        yield return new WaitForEndOfFrame();
        string path = Application.persistentDataPath + "/screenshot_" +
                      System.DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".png";
        ScreenCapture.CaptureScreenshot(path);
        yield return new WaitForSeconds(0.3f);
        FlutterBridge.Send("screenshotSaved:" + path);
    }

    GameObject GetPrefabForType(string type) => type switch
    {
        "spider"    => spiderPrefab,
        "cockroach" => cockroachPrefab,
        "beetle"    => beetlePrefab,
        "ladybug"   => ladybugPrefab,
        "bee"       => beePrefab,
        "scorpion"  => scorpionPrefab,
        "centipede" => centipedePrefab,
        "ant"       => antPrefab,
        _           => spiderPrefab,
    };
}
