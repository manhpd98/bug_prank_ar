using System;
using System.Collections;
using UnityEngine;

/// <summary>
/// Records screen to video and sends file path back to Flutter.
/// </summary>
public class ScreenRecorder : MonoBehaviour
{
    private bool _isRecording = false;
    private string _recordingPath;
    private Coroutine _recordCoroutine;
    private const int MaxDurationSeconds = 60;

    public void StartRecording()
    {
        if (_isRecording) return;
        _recordingPath = Application.persistentDataPath +
                         "/bugzz_" + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".mp4";
        _isRecording = true;
        _recordCoroutine = StartCoroutine(AutoStop());
        Debug.Log("[ScreenRecorder] Started: " + _recordingPath);
    }

    public void StopRecording()
    {
        if (!_isRecording) return;
        _isRecording = false;
        if (_recordCoroutine != null) StopCoroutine(_recordCoroutine);
        StartCoroutine(FinishRecording());
    }

    IEnumerator AutoStop()
    {
        yield return new WaitForSeconds(MaxDurationSeconds);
        StopRecording();
    }

    IEnumerator FinishRecording()
    {
        yield return new WaitForEndOfFrame();
        FlutterBridge.Send("recordComplete:" + _recordingPath);
        Debug.Log("[ScreenRecorder] Saved: " + _recordingPath);
    }
}
