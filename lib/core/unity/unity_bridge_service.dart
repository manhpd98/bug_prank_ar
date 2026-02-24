import 'package:flutter/services.dart';
import 'package:flutter_unity_widget/flutter_unity_widget.dart';
import '../../models/bug_type.dart';

/// Bridge service between Flutter and Unity.
/// Flutter sends commands to Unity via postMessage.
/// Unity sends events back via UnityMessage handler.
class UnityBridgeService {
  static const _gameObject = 'BugARController';

  UnityWidgetController? _controller;
  Function(bool)? onFaceDetected;
  Function(String)? onRecordComplete;
  Function()? onUnityReady;

  void setController(UnityWidgetController controller) {
    _controller = controller;
  }

  // ─── Flutter → Unity Commands ────────────────────────────────

  /// Select the type of bug to show on face
  void selectBug(BugType bug) {
    _send('SelectBug', bug.unityPrefabName);
  }

  /// Set number of bugs on screen (1-5)
  void setBugCount(int count) {
    _send('SetBugCount', count.toString());
  }

  /// Set crawl behavior mode
  void setCrawlMode(CrawlMode mode) {
    _send('SetCrawlMode', mode.name);
  }

  /// Trigger bug attack animation (many bugs swarming)
  void triggerAttack() {
    _send('TriggerAttack', '');
  }

  /// Switch between front and back camera
  void switchCamera(bool isFront) {
    _send('SwitchCamera', isFront ? 'front' : 'back');
  }

  /// Start recording screen from Unity side
  void startRecording() {
    _send('StartRecord', '');
  }

  /// Stop recording and get file path
  void stopRecording() {
    _send('StopRecord', '');
  }

  /// Take a screenshot from Unity
  void takeScreenshot() {
    _send('TakeScreenshot', '');
  }

  // ─── Unity → Flutter Events ──────────────────────────────────

  /// Handle messages coming from Unity C# scripts
  void handleUnityMessage(dynamic message) {
    final data = message.toString();

    if (data.startsWith('faceDetected:')) {
      final detected = data.split(':').last == 'true';
      onFaceDetected?.call(detected);
    } else if (data.startsWith('recordComplete:')) {
      final path = data.split(':').last;
      onRecordComplete?.call(path);
    } else if (data == 'unityReady') {
      onUnityReady?.call();
    }
  }

  void _send(String methodName, String message) {
    try {
      _controller?.postMessage(_gameObject, methodName, message);
    } on PlatformException catch (e) {
      // Ignore if Unity not ready yet
      print('[UnityBridge] postMessage failed: $e');
    }
  }

  void dispose() {
    _controller?.dispose();
    _controller = null;
  }
}
