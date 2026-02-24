import 'package:flutter/material.dart';

/// Circular face outline guide shown when no face is detected
class FaceGuideWidget extends StatefulWidget {
  const FaceGuideWidget({super.key});

  @override
  State<FaceGuideWidget> createState() => _FaceGuideWidgetState();
}

class _FaceGuideWidgetState extends State<FaceGuideWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black.withOpacity(0.4),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, child) => Transform.scale(
                scale: _pulseAnim.value,
                child: child,
              ),
              child: Container(
                width: size.width * 0.55,
                height: size.width * 0.75,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size.width * 0.35),
                  border: Border.all(
                    color: const Color(0xFFFF4444).withOpacity(0.8),
                    width: 2.5,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.face_retouching_natural,
                    color: Colors.white30,
                    size: 64,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Point camera at your face',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
