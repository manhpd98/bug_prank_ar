using UnityEngine;

/// <summary>
/// FlutterBridge: sends messages from Unity back to Flutter.
/// 
/// On Android: uses AndroidJNI to call the Flutter plugin's message receiver.
/// On iOS: uses UnitySendMessage (standard Unity → native message).
/// In Editor: logs to console.
/// 
/// Important: The Flutter side must listen on FlutterUnityBridge gameObject / OnUnityMessage method.
/// </summary>
public static class FlutterBridge
{
    /// <summary>
    /// Send a message string to Flutter.
    /// Format convention: "eventName:payload" e.g. "screenshotSaved:/path/file.png"
    /// </summary>
    public static void Send(string message)
    {
#if UNITY_ANDROID && !UNITY_EDITOR
        try
        {
            using var unityPlayer = new AndroidJavaClass("com.unity3d.player.UnityPlayer");
            var activity = unityPlayer.GetStatic<AndroidJavaObject>("currentActivity");
            using var bridge = new AndroidJavaClass("com.bugprank.bug_prank_ar.FlutterUnityBridgeHelper");
            bridge.CallStatic("sendToFlutter", message);
        }
        catch (System.Exception e)
        {
            // Fallback to UnitySendMessage which works with flutter_unity_widget
            Debug.LogWarning("[FlutterBridge] JNI call failed, using UnitySendMessage: " + e.Message);
            UnitySendMessageFallback(message);
        }
#elif UNITY_IOS && !UNITY_EDITOR
        UnitySendMessageFallback(message);
#else
        Debug.Log("[FlutterBridge → Flutter] " + message);
#endif
    }

    private static void UnitySendMessageFallback(string message)
    {
        // flutter_unity_widget listens for GameObject "FlutterUnityBridge" 
        // with method "OnUnityMessage" on the C# side proxy
        var go = GameObject.Find("FlutterUnityBridge");
        if (go != null)
            go.SendMessage("OnUnityMessage", message, SendMessageOptions.DontRequireReceiver);
    }
}
