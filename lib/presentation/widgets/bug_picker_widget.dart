import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/bug_type.dart';
import '../controllers/ar_controller.dart';
import '../../core/unity/unity_bridge_service.dart';

class BugPickerWidget extends StatelessWidget {
  final ARController controller;
  final UnityBridgeService bridge;

  const BugPickerWidget({
    super.key,
    required this.controller,
    required this.bridge,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: BugType.values.length,
        itemBuilder: (context, index) {
          final bug = BugType.values[index];
          return Obx(() => _BugItem(
                bug: bug,
                isSelected: controller.selectedBug.value == bug,
                isPremiumLocked: bug.isPremium && !controller.isPremium.value,
                onTap: () {
                  if (bug.isPremium && !controller.isPremium.value) {
                    Get.toNamed('/premium');
                    return;
                  }
                  controller.selectBug(bug);
                  bridge.selectBug(bug);
                },
              ).animate().fadeIn(delay: (index * 50).ms).scale(
                  begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack));
        },
      ),
    );
  }
}

class _BugItem extends StatelessWidget {
  final BugType bug;
  final bool isSelected;
  final bool isPremiumLocked;
  final VoidCallback onTap;

  const _BugItem({
    required this.bug,
    required this.isSelected,
    required this.isPremiumLocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        width: 72,
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? Colors.white.withOpacity(0.9)
                          : Colors.black.withOpacity(0.4),
                      border: Border.all(
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withOpacity(0.2),
                        width: isSelected ? 3 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.5),
                                blurRadius: 15,
                                spreadRadius: -2,
                              )
                            ]
                          : [],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          bug.emoji,
                          style: TextStyle(fontSize: isSelected ? 34 : 28),
                        ),
                        if (isPremiumLocked)
                          Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black54,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.lock_rounded,
                                color: Color(0xFFFFD700),
                                size: 22,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              bug.displayName.toUpperCase(),
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
                letterSpacing: 0.5,
                shadows: const [
                  Shadow(
                      color: Colors.black54,
                      blurRadius: 4,
                      offset: Offset(0, 1))
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
