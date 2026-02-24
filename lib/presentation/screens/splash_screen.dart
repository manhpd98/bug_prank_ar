import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide GetNumUtils;
import 'package:flutter_animate/flutter_animate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startNavigation();
  }

  void _startNavigation() {
    Timer(const Duration(seconds: 4), () {
      Get.offAllNamed('/onboarding');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0D0D0D),
              Color(0xFF1E0000),
              Color(0xFF2D0707),
              Color(0xFF0D0D0D),
            ],
            stops: [0.0, 0.3, 0.6, 1.0],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background ambient glow
            Positioned(
              top: -100,
              right: -50,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFF4444).withOpacity(0.05),
                ),
              ).animate().fadeOut(duration: 2.seconds),
            ),

            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Color(0xFFFF4444), Color(0xFF660000)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF4444).withOpacity(0.4),
                        blurRadius: 50,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('🕷️', style: TextStyle( fontSize: 70 )),
                  ),
                )
                .animate()
                .scale(duration: 800.ms, curve: Curves.elasticOut)
                .shimmer(delay: 1.seconds, duration: 1.5.seconds, color: Colors.white24),

                const SizedBox(height: 32),

                // App Name
                const Text(
                  'BUGZZ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 12,
                  ),
                )
                .animate()
                .fadeIn(delay: 400.ms, duration: 800.ms)
                .slideY(begin: 0.2, end: 0),

                const SizedBox(height: 8),

                // Tagline
                const Text(
                  'Insect Prank Filters',
                  style: TextStyle(
                    color: Color(0xFFFF6666),
                    fontSize: 16,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w300,
                  ),
                )
                .animate()
                .fadeIn(delay: 800.ms, duration: 800.ms)
                .slideY(begin: 0.2, end: 0),
              ],
            ),

            // Bottom loading
            Positioned(
              bottom: 80,
              child: Column(
                children: [
                  SizedBox(
                    width: 40,
                    height: 2,
                    child: LinearProgressIndicator(
                      backgroundColor: Colors.white10,
                      color: const Color(0xFFFF4444),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'CALIBRATING AR CORE',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 10,
                      letterSpacing: 2,
                    ),
                  )
                  .animate(onPlay: (c) => c.repeat())
                  .shimmer(duration: 2.seconds),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
