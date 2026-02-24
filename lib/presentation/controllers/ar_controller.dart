import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../models/bug_type.dart';

class ARController extends GetxController {
  // ─── Bug Selection ───────────────────────────────────────────
  final selectedBug = BugType.spider.obs;
  final bugCount = 1.obs;           // 1 to 5 bugs simultaneously
  final crawlMode = CrawlMode.crawl.obs;

  // ─── Face & AR State ─────────────────────────────────────────
  final faceDetected = false.obs;
  final isUnityReady = false.obs;

  // ─── Recording ───────────────────────────────────────────────
  final isRecording = false.obs;
  final recordingSeconds = 0.obs;
  final lastSavedPath = ''.obs;

  // ─── Purchase ────────────────────────────────────────────────
  final isPremium = false.obs;

  // ─── UI State ────────────────────────────────────────────────
  final showControls = true.obs;
  final isFrontCamera = true.obs;

  final _storage = GetStorage();
  static const _kIsPremium = 'is_premium';

  @override
  void onInit() {
    super.onInit();
    isPremium.value = _storage.read(_kIsPremium) ?? false;
  }

  void selectBug(BugType bug) {
    if (bug.isPremium && !isPremium.value) {
      Get.toNamed('/premium');
      return;
    }
    selectedBug.value = bug;
  }

  void setBugCount(int count) {
    bugCount.value = count.clamp(1, 5);
  }

  void setCrawlMode(CrawlMode mode) {
    crawlMode.value = mode;
  }

  void toggleCamera() {
    isFrontCamera.value = !isFrontCamera.value;
  }

  void toggleControls() {
    showControls.value = !showControls.value;
  }

  void onFaceDetected(bool detected) {
    faceDetected.value = detected;
  }

  void onUnityReady() {
    isUnityReady.value = true;
    debugPrint('[AR] Unity is ready');
  }

  void onRecordingComplete(String filePath) {
    isRecording.value = false;
    recordingSeconds.value = 0;
    lastSavedPath.value = filePath;
    Get.toNamed('/result', arguments: {'path': filePath, 'isVideo': true});
  }

  void setPremium(bool value) {
    isPremium.value = value;
    _storage.write(_kIsPremium, value);
  }
}
