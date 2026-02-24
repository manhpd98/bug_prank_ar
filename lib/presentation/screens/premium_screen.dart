import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide GetNumUtils;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:flutter_animate/flutter_animate.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  final InAppPurchase _iap = InAppPurchase.instance;
  bool _loading = false;

  final _features = const [
    _Feature('🦂', 'Elite Scorpion', 'Ultra-realistic giant desert predator'),
    _Feature('🦟', 'Nightmare Centipede', 'Realistic crawling with 100+ legs'),
    _Feature('🐜', 'Swarm Attack', 'Unleash a colony of army ants'),
    _Feature('🎥', 'Pro Recording', 'No watermarks, 4K bitrate, fast export'),
    _Feature('♾️', 'Bug Swarm', 'Place up to 10 bugs simultaneously'),
  ];

  Future<void> _purchasePack() async {
    setState(() => _loading = true);
    // Simulating purchase for demo
    await Future.delayed(2.seconds);
    if (mounted) setState(() => _loading = false);
    Get.snackbar(
      'PREMIUM UNLOCKED',
      'All bugs and features are now available!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFFFD700).withOpacity(0.9),
      colorText: Colors.black,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Gradient & Ambient Glow
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF1A0D00),
                    Color(0xFF000000),
                    Color(0xFF0D0000),
                  ],
                ),
              ),
            ),
          ),
          
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFD700).withOpacity(0.05),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(1, 1), end: const Offset(1.5, 1.5), duration: 5.seconds),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top controls
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white24, size: 28),
                        onPressed: () => Get.back(),
                      ),
                    ],
                  ),
                ),

                // Title Section
                const Text('👑', style: TextStyle(fontSize: 64))
                    .animate()
                    .scale(duration: 800.ms, curve: Curves.elasticOut)
                    .shimmer(delay: 1.seconds, duration: 2.seconds),
                
                const SizedBox(height: 16),
                
                const Text(
                  'BUGZZ PRO',
                  style: TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                  ),
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3, end: 0),
                
                const Text(
                  'THE ULTIMATE PRANK PACK',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3, end: 0),

                const SizedBox(height: 48),

                // Features
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: _features.length,
                    itemBuilder: (context, index) {
                      return _FeatureTile(feature: _features[index])
                          .animate()
                          .fadeIn(delay: (600 + (index * 100)).ms)
                          .slideX(begin: 0.1, end: 0);
                    },
                  ),
                ),

                // Footer section
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                          child: GestureDetector(
                            onTap: _loading ? null : _purchasePack,
                            child: Container(
                              width: double.infinity,
                              height: 64,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.5), width: 1.5),
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFFD700), Color(0xFFCCAC00)],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFFD700).withOpacity(0.3),
                                    blurRadius: 25,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _loading
                                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3))
                                    : const Text(
                                        'UNLOCK ALL NOW — \$1.99',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ).animate().shimmer(delay: 2.seconds, duration: 2.seconds, color: Colors.white38),
                      
                      const SizedBox(height: 16),
                      
                      const Text(
                        'Lifetime access • One-time purchase',
                        style: TextStyle(color: Colors.white24, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      
                      const SizedBox(height: 4),
                      
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          'RESTORE PURCHASE',
                          style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.bold),
                        ),
                      ),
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
}

class _Feature {
  final String emoji;
  final String title;
  final String subtitle;
  const _Feature(this.emoji, this.title, this.subtitle);
}

class _FeatureTile extends StatelessWidget {
  final _Feature feature;
  const _FeatureTile({required this.feature});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withOpacity(0.04),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Text(feature.emoji, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  feature.subtitle,
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_rounded, color: Color(0xFFFFD700), size: 18),
        ],
      ),
    );
  }
}
