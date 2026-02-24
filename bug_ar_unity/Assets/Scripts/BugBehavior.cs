using System.Collections;
using UnityEngine;
using UnityEngine.XR.ARFoundation;
using Unity.Collections;

/// <summary>
/// Controls individual bug movement on the AR face mesh.
/// Uses face mesh vertices to make bugs crawl realistically on face surface.
/// </summary>
[RequireComponent(typeof(Animator))]
public class BugBehavior : MonoBehaviour
{
    [Header("References")]
    public ARFace targetFace;

    [Header("Movement")]
    public float crawlSpeed = 0.015f;
    public float rotationSpeed = 5f;
    public int anchorIndex = 0;  // Which starting region (0-4)

    // Face mesh vertex index anchors for different face regions
    private static readonly int[] FaceRegions =
    {
        10,   // Top of head
        151,  // Forehead
        4,    // Nose tip
        234,  // Left cheek
        454,  // Right cheek
        152,  // Chin
        33,   // Left eye area
        263,  // Right eye area
    };

    private Animator _animator;
    private string _mode = "crawl";
    private int _currentVertexIndex;
    private int _targetVertexIndex;
    private float _crawlProgress = 0f;
    private bool _isMoving = false;

    void Awake()
    {
        _animator = GetComponent<Animator>();
    }

    void Start()
    {
        _currentVertexIndex = FaceRegions[anchorIndex % FaceRegions.Length];
        _targetVertexIndex = GetRandomFaceVertex();
        PlaceAtVertex(_currentVertexIndex);
    }

    void Update()
    {
        if (targetFace == null) return;

        switch (_mode)
        {
            case "crawl":   UpdateCrawl(); break;
            case "static":  UpdateStatic(); break;
            case "attack":  UpdateAttack(); break;
        }
    }

    public void SetMode(string mode)
    {
        _mode = mode;
        switch (mode)
        {
            case "crawl":
                _animator.SetBool("IsWalking", true);
                _animator.SetBool("IsAttacking", false);
                break;
            case "static":
                _animator.SetBool("IsWalking", false);
                _animator.SetBool("IsAttacking", false);
                break;
            case "attack":
                _animator.SetBool("IsWalking", true);
                _animator.SetBool("IsAttacking", true);
                _animator.SetTrigger("Attack");
                break;
        }
    }

    // ─── Crawl Update ─────────────────────────────────────────

    void UpdateCrawl()
    {
        if (!_isMoving)
        {
            StartCoroutine(CrawlToNextTarget());
        }
    }

    IEnumerator CrawlToNextTarget()
    {
        _isMoving = true;
        _targetVertexIndex = GetRandomFaceVertex();

        Vector3 startPos = transform.position;
        Quaternion startRot = transform.rotation;

        float duration = Vector3.Distance(startPos, GetVertexWorldPos(_targetVertexIndex))
                         / crawlSpeed;
        float elapsed = 0f;

        while (elapsed < duration)
        {
            elapsed += Time.deltaTime;
            float t = Mathf.SmoothStep(0, 1, elapsed / duration);

            Vector3 targetPos = GetVertexWorldPos(_targetVertexIndex);
            transform.position = Vector3.Lerp(startPos, targetPos, t);

            // Face the direction of movement
            Vector3 dir = targetPos - transform.position;
            if (dir.sqrMagnitude > 0.0001f)
            {
                Quaternion targetRot = Quaternion.LookRotation(dir, GetFaceNormal(_targetVertexIndex));
                transform.rotation = Quaternion.Slerp(
                    transform.rotation, targetRot, rotationSpeed * Time.deltaTime);
            }

            yield return null;
        }

        PlaceAtVertex(_targetVertexIndex);
        _currentVertexIndex = _targetVertexIndex;

        // Small pause before next crawl
        yield return new WaitForSeconds(Random.Range(0.1f, 0.5f));
        _isMoving = false;
    }

    // ─── Static Update ────────────────────────────────────────

    void UpdateStatic()
    {
        // Just follow the face while staying at same vertex
        PlaceAtVertex(_currentVertexIndex);
    }

    // ─── Attack Update ────────────────────────────────────────

    void UpdateAttack()
    {
        // Fast crawl in attack mode
        crawlSpeed = 0.05f;
        UpdateCrawl();
    }

    // ─── Helpers ─────────────────────────────────────────────

    void PlaceAtVertex(int vertexIndex)
    {
        if (targetFace?.vertices == null) return;

        var vertices = targetFace.vertices;
        var normals = targetFace.normals;

        if (vertexIndex >= vertices.Length) return;

        // Convert face-local position to world space
        Vector3 localPos = vertices[vertexIndex];
        Vector3 worldPos = targetFace.transform.TransformPoint(localPos);
        transform.position = worldPos;

        // Orient to face normal (so bug lies flat on face)
        if (normals.IsCreated && vertexIndex < normals.Length)
        {
            Vector3 worldNormal = targetFace.transform.TransformDirection(normals[vertexIndex]);
            transform.rotation = Quaternion.LookRotation(
                GetRandomTangent(worldNormal), worldNormal);
        }
    }

    Vector3 GetVertexWorldPos(int vertexIndex)
    {
        if (targetFace?.vertices == null || vertexIndex >= targetFace.vertices.Length)
            return transform.position;
        return targetFace.transform.TransformPoint(targetFace.vertices[vertexIndex]);
    }

    Vector3 GetFaceNormal(int vertexIndex)
    {
        if (!targetFace.normals.IsCreated || vertexIndex >= targetFace.normals.Length)
            return Vector3.up;
        return targetFace.transform.TransformDirection(targetFace.normals[vertexIndex]);
    }

    Vector3 GetRandomTangent(Vector3 normal)
    {
        Vector3 arbitrary = Mathf.Abs(normal.y) < 0.9f ? Vector3.up : Vector3.right;
        return Vector3.Cross(normal, arbitrary).normalized;
    }

    int GetRandomFaceVertex()
    {
        // Pick from vertex regions, 0-467 are all valid ARKit/ARCore face mesh vertices
        int[] validRegions = FaceRegions;
        // Also allow some random intermediate vertices for variety
        if (Random.value > 0.5f && targetFace?.vertices != null && targetFace.vertices.Length > 0)
        {
            return Random.Range(0, targetFace.vertices.Length);
        }
        return validRegions[Random.Range(0, validRegions.Length)];
    }
}
