import 'package:flutter/material.dart';
import 'package:get/get.dart' hide GetNumUtils;
import 'package:flutter_unity_widget/flutter_unity_widget.dart';
import '../controllers/ar_controller.dart';
import '../../core/unity/unity_bridge_service.dart';
import '../widgets/bug_picker_widget.dart';
import '../widgets/ar_controls_widget.dart';
import '../widgets/face_guide_widget.dart';
import 'package:permission_handler/permission_handler.dart';

class ARCameraScreen extends StatefulWidget {
  const ARCameraScreen({super.key});

  @override
  State<ARCameraScreen> createState() => _ARCameraScreenState();
}

class _ARCameraScreenState extends State<ARCameraScreen>
    with TickerProviderStateMixin {
  final ARController _arController = Get.find();
  final UnityBridgeService _bridge = Get.find();

  late AnimationController _fadeController;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _requestCameraPermission();
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      setState(() => _hasPermission = true);
    } else {
      // Handle denied permission
      setState(() => _hasPermission = false);
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _onUnityCreated(UnityWidgetController controller) {
    _bridge.setController(controller);
    _bridge.onFaceDetected = (detected) {
      _arController.onFaceDetected(detected);
      if (detected && !_fadeController.isCompleted) {
        _fadeController.forward();
      }
    };
    _bridge.onRecordComplete = _arController.onRecordingComplete;
    _bridge.onUnityReady = _arController.onUnityReady;
  }

  void _onUnityMessage(dynamic message) {
    _bridge.handleUnityMessage(message.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ── Unity AR View (full screen) ──
          if (_hasPermission)
            UnityWidget(
              onUnityCreated: _onUnityCreated,
              onUnityMessage: _onUnityMessage,
              useAndroidViewSurface: true,
              fullscreen: true,
            )
          else
            const Center(
              child: CircularProgressIndicator(),
            ),

          // ── Face Guide Overlay (shown when no face detected) ──
          Obx(() => AnimatedOpacity(
                opacity: _arController.faceDetected.value ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 500),
                child: const FaceGuideWidget(),
              )),

          // ── Top Bar ──
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CircleButton(
                    icon: Icons.close_rounded,
                    onTap: () => Get.back(),
                  ),
                  const Text(
                    'BUGZZ AR',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                        shadows: [
                          Shadow(
                              color: Colors.black54,
                              blurRadius: 4,
                              offset: Offset(0, 1))
                        ]),
                  ),
                  _CircleButton(
                    icon: Icons.settings_rounded,
                    onTap: () => Get.toNamed('/settings'),
                  ),
                ],
              ),
            ),
          ),

          // ── Right Sidebar Controls ──
          Positioned(
            right: 16,
            top: 100,
            child: Obx(() => AnimatedOpacity(
                  opacity: _arController.showControls.value &&
                          !_arController.isRecording.value
                      ? 1.0
                      : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: ARSidebarControlsWidget(
                    controller: _arController,
                    bridge: _bridge,
                  ),
                )),
          ),

          // ── Bottom UI Panel (Bug Carousel & Camera Button) ──
          Positioned(
            left: 0,
            right: 0,
            bottom: 30, // Elevate slightly above the bottom edge
            child: Obx(() => AnimatedOpacity(
                  opacity: _arController.showControls.value ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 400),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Bug picker carousel
                      AnimatedOpacity(
                        opacity: _arController.isRecording.value ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: BugPickerWidget(
                          controller: _arController,
                          bridge: _bridge,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Smart Capture Button (Photo / Video)
                      SmartCaptureButton(
                        controller: _arController,
                        bridge: _bridge,
                      ),
                    ],
                  ),
                )),
          ),

          // ── Recording timer (Top center, subtle) ──
          Obx(() => _arController.isRecording.value
              ? Positioned(
                  top: 60,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: _RecordingTimer(
                      seconds: _arController.recordingSeconds.value,
                    ),
                  ),
                )
              : const SizedBox.shrink()),
        ],
      ),
    );
  }
}

// ── Small circular icon button ─────────────────────────────────
class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white30, width: 1.5),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

// ── Recording timer indicator ──────────────────────────────────
class _RecordingTimer extends StatelessWidget {
  final int seconds;
  const _RecordingTimer({required this.seconds});

  String _format(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFF2222).withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _BlinkingDot(),
          const SizedBox(width: 8),
          Text(
            _format(seconds),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

class _BlinkingDot extends StatefulWidget {
  const _BlinkingDot();

  @override
  State<_BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<_BlinkingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _c,
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
