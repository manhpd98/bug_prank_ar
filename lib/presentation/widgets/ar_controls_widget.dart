import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../controllers/ar_controller.dart';
import '../../core/unity/unity_bridge_service.dart';
import '../../models/bug_type.dart';

class SmartCaptureButton extends StatefulWidget {
  final ARController controller;
  final UnityBridgeService bridge;

  const SmartCaptureButton({
    super.key,
    required this.controller,
    required this.bridge,
  });

  @override
  State<SmartCaptureButton> createState() => _SmartCaptureButtonState();
}

class _SmartCaptureButtonState extends State<SmartCaptureButton>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  void _onTap() {
    if (widget.controller.isRecording.value) {
      _stopRecording();
      return;
    }
    widget.bridge.takeScreenshot();
    _showFlash(context);
  }

  void _onLongPressStart(LongPressStartDetails details) {
    if (!widget.controller.isRecording.value) {
      _startRecording();
    }
  }

  void _onLongPressEnd(LongPressEndDetails details) {
    if (widget.controller.isRecording.value) {
      _stopRecording();
    }
  }

  void _startRecording() {
    widget.controller.isRecording.value = true;
    widget.controller.recordingSeconds.value = 0;
    widget.bridge.startRecording();
    _pulse.repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      widget.controller.recordingSeconds.value++;
      if (widget.controller.recordingSeconds.value >= 60) {
        _stopRecording();
      }
    });
  }

  void _stopRecording() {
    _timer?.cancel();
    _pulse.stop();
    widget.bridge.stopRecording();
    widget.controller.isRecording.value = false;
  }

  void _showFlash(BuildContext context) {
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (_) =>
          Container(color: Colors.white).animate().fadeOut(duration: 200.ms),
    );
    overlay.insert(entry);
    Future.delayed(200.ms, entry.remove);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final recording = widget.controller.isRecording.value;
      return GestureDetector(
        onTap: _onTap,
        onLongPressStart: _onLongPressStart,
        onLongPressEnd: _onLongPressEnd,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (recording)
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: const Color(0xFFFF2222).withOpacity(0.5),
                      width: 3),
                ),
              )
                  .animate(onPlay: (c) => c.repeat())
                  .scale(begin: const Offset(1, 1), end: const Offset(1.3, 1.3))
                  .fadeOut(),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: recording
                    ? Colors.transparent
                    : Colors.white.withOpacity(0.2),
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: Center(
                child: AnimatedContainer(
                  duration: 200.ms,
                  width: recording ? 35 : 70,
                  height: recording ? 35 : 70,
                  decoration: BoxDecoration(
                    color: recording ? const Color(0xFFFF2222) : Colors.white,
                    borderRadius: BorderRadius.circular(recording ? 8 : 35),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class ARSidebarControlsWidget extends StatelessWidget {
  final ARController controller;
  final UnityBridgeService bridge;

  const ARSidebarControlsWidget({
    super.key,
    required this.controller,
    required this.bridge,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Camera flip
        _FlipButton(controller: controller, bridge: bridge)
            .animate()
            .fadeIn(delay: 100.ms)
            .slideX(begin: 0.5, end: 0),
        const SizedBox(height: 16),

        // Bug count selector cycle
        _BugCountCycleButton(controller: controller, bridge: bridge)
            .animate()
            .fadeIn(delay: 200.ms)
            .slideX(begin: 0.5, end: 0),
        const SizedBox(height: 16),

        // Crawl mode toggle
        _ModeButton(controller: controller, bridge: bridge)
            .animate()
            .fadeIn(delay: 300.ms)
            .slideX(begin: 0.5, end: 0),
        const SizedBox(height: 16),

        // Attack button
        _AttackButton(bridge: bridge)
            .animate()
            .fadeIn(delay: 400.ms)
            .slideX(begin: 0.5, end: 0),
      ],
    );
  }
}

// ── Bug count cycle button ────────────────────────────────────
class _BugCountCycleButton extends StatelessWidget {
  final ARController controller;
  final UnityBridgeService bridge;

  const _BugCountCycleButton({required this.controller, required this.bridge});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = controller.bugCount.value;
      return _ControlButton(
        icon: Icons.bug_report_rounded,
        label: 'x$count BUGS',
        size: 48,
        onTap: () {
          final nextCount = count < 5 ? count + 1 : 1;
          controller.setBugCount(nextCount);
          bridge.setBugCount(nextCount);
        },
      );
    });
  }
}

// ── Crawl mode toggle ──────────────────────────────────────────
class _ModeButton extends StatelessWidget {
  final ARController controller;
  final UnityBridgeService bridge;

  const _ModeButton({required this.controller, required this.bridge});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final mode = controller.crawlMode.value;
      return _ControlButton(
        icon: mode == CrawlMode.crawl
            ? Icons.directions_run_rounded
            : Icons.pin_drop_rounded,
        label: mode.displayName.toUpperCase(),
        size: 48,
        onTap: () {
          final next =
              mode == CrawlMode.crawl ? CrawlMode.static_ : CrawlMode.crawl;
          controller.setCrawlMode(next);
          bridge.setCrawlMode(next);
        },
      );
    });
  }
}

// ── Attack mode button ─────────────────────────────────────────
class _AttackButton extends StatelessWidget {
  final UnityBridgeService bridge;
  const _AttackButton({required this.bridge});

  @override
  Widget build(BuildContext context) {
    return _ControlButton(
      icon: Icons.warning_amber_rounded,
      label: 'ATTACK!',
      size: 48,
      color: const Color(0xFFFF6B00),
      onTap: bridge.triggerAttack,
    );
  }
}

// ── Camera flip button ─────────────────────────────────────────
class _FlipButton extends StatelessWidget {
  final ARController controller;
  final UnityBridgeService bridge;

  const _FlipButton({required this.controller, required this.bridge});

  @override
  Widget build(BuildContext context) {
    return _ControlButton(
      icon: Icons.flip_camera_ios_rounded,
      label: 'FLIP',
      size: 48,
      onTap: () {
        controller.toggleCamera();
        bridge.switchCamera(controller.isFrontCamera.value);
      },
    );
  }
}

// ── Reusable control button ────────────────────────────────────
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final double size;
  final Color? color;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.size,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(size / 2),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (color ?? Colors.white).withOpacity(0.12),
                  border: Border.all(
                    color: (color ?? Colors.white).withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child:
                    Icon(icon, color: color ?? Colors.white, size: size * 0.45),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
              shadows: [
                Shadow(
                    color: Colors.black54, blurRadius: 4, offset: Offset(0, 1))
              ],
            ),
          ),
        ],
      ),
    );
  }
}
