import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../../controllers/app_controller.dart';

/// XP 弹出动画组件。
/// 监听 AppController 的 xpPopupTick，当增加时触发金色弹窗动画。
/// 显示获得的 XP 数量以及是否升级。
class XpPopup extends StatelessWidget {
  const XpPopup({super.key});

  @override
  Widget build(BuildContext context) {
    final appCtrl = AppController.to;

    return Obx(() {
      final tick = appCtrl.xpPopupTick.value;
      if (tick == 0) return const SizedBox.shrink();

      final xp = appCtrl.lastXpPopup.value;
      final level = appCtrl.lastLevel.value;

      return Positioned(
        top: 100,
        left: 0,
        right: 0,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('⭐', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '+$xp XP',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (level > 1)
                      Text(
                        'Level $level! 🎉',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          )
              .animate(key: ValueKey(tick))
              .fadeIn(duration: 300.ms)
              .slideY(begin: -0.5, end: 0, duration: 300.ms)
              .then(delay: const Duration(milliseconds: 1500))
              .fadeOut(duration: 500.ms)
              .slideY(begin: 0, end: -0.5, duration: 500.ms),
        ),
      );
    });
  }
}
