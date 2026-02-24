import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide GetNumUtils;
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final String filePath;
  late final bool isVideo;
  VideoPlayerController? _videoController;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    filePath = args['path'] as String;
    isVideo = args['isVideo'] as bool? ?? false;

    if (isVideo) {
      _videoController = VideoPlayerController.file(File(filePath))
        ..initialize().then((_) {
          setState(() {});
          _videoController!.setLooping(true);
          _videoController!.play();
        });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _saveToGallery() async {
    try {
      if (isVideo) {
        await Gal.putVideo(filePath);
      } else {
        await Gal.putImage(filePath);
      }
      setState(() => _saved = true);
      Get.snackbar(
        'SUCCESS',
        'Saved to your gallery ✨',
        backgroundColor: Colors.white.withOpacity(0.9),
        colorText: Colors.black,
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(20),
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar('Error', 'Could not save file');
    }
  }

  Future<void> _share() async {
    await Share.shareXFiles([XFile(filePath)]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background ambient light
          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFF4444).withOpacity(0.05),
              ),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).fadeOut(duration: 3.seconds),

          SafeArea(
            child: Column(
              children: [
                // ── Top Bar ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 20),
                        onPressed: () => Get.back(),
                      ),
                      const Text(
                        'REVIEW PRANK',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(width: 48), // Balance
                    ],
                  ).animate().fadeIn().slideY(begin: -0.5, end: 0),
                ),

                // ── Media Preview ──
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: isVideo ? _buildVideoPlayer() : _buildImage(),
                    ),
                  ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                ),

                // ── Action Buttons ──
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      // Save button (glassmorphism style)
                      _ActionButton(
                        icon: _saved ? Icons.check_rounded : Icons.save_alt_rounded,
                        label: _saved ? 'SAVED TO GALLERY' : 'SAVE TO GALLERY',
                        color: _saved ? Colors.green : const Color(0xFFFF4444),
                        onTap: _saved ? null : _saveToGallery,
                        isPrimary: true,
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3, end: 0),
                      
                      const SizedBox(height: 16),
                      
                      // Share button
                      Row(
                        children: [
                          Expanded(
                            child: _ActionButton(
                              icon: Icons.share_rounded,
                              label: 'SHARE',
                              color: Colors.white,
                              onTap: _share,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ActionButton(
                              icon: Icons.refresh_rounded,
                              label: 'REDO',
                              color: Colors.white,
                              onTap: () => Get.back(),
                              outline: true,
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3, end: 0),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (_videoController?.value.isInitialized ?? false) {
      return Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _videoController!.value.size.width,
                height: _videoController!.value.size.height,
                child: VideoPlayer(_videoController!),
              ),
            ),
          ),
          // Gradient overlay for better look
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.2),
                    Colors.transparent,
                    Colors.black.withOpacity(0.2),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Container(
      color: Colors.black26,
      child: const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF4444)),
      ),
    );
  }

  Widget _buildImage() {
    return Image.file(
      File(filePath),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool outline;
  final bool isPrimary;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
    this.outline = false,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: outline 
                ? Colors.transparent 
                : (isPrimary ? color : Colors.white.withOpacity(0.1)),
              border: Border.all(
                color: outline ? Colors.white24 : Colors.transparent, 
                width: 1.5,
              ),
              boxShadow: isPrimary ? [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                )
              ] : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
