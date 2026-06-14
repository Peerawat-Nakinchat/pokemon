// ไฟล์: lib/widgets/battle_result_overlay.dart
import 'dart:ui';
import 'package:flutter/material.dart';

// 1. ฟังก์ชันสำหรับเรียกใช้ Overlay
void showBattleResultOverlay(BuildContext context, {required bool isVictory}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: false, 
    barrierColor: Colors.black.withOpacity(0.6), 
    transitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (context, animation, secondaryAnimation) {
      return const SizedBox(); 
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
      return ScaleTransition(
        scale: curve,
        child: FadeTransition(
          opacity: animation,
          child: BattleResultWidget(isVictory: isVictory),
        ),
      );
    },
  );
}

// 2. ตัว Widget UI
class BattleResultWidget extends StatelessWidget {
  final bool isVictory;

  const BattleResultWidget({Key? key, required this.isVictory}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color mainColor = isVictory ? Colors.amberAccent : Colors.redAccent;
    final String title = isVictory ? 'VICTORY!' : 'DEFEAT...';
    final String subtitle = isVictory 
        ? 'ขีดสุดแห่งพลัง ชัยชนะเป็นของคุณ!' 
        : 'การต่อสู้จบลง แต่การเดินทางยังไม่จบ!';
    final IconData icon = isVictory ? Icons.emoji_events : Icons.sentiment_very_dissatisfied;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5), 
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 50),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: mainColor, width: 3),
              boxShadow: [
                BoxShadow(
                  color: mainColor.withOpacity(isVictory ? 0.6 : 0.3),
                  blurRadius: 30,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 100, color: mainColor),
                const SizedBox(height: 20),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 4,
                    shadows: [
                      Shadow(color: mainColor, blurRadius: 20),
                      Shadow(color: mainColor, blurRadius: 40),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 10,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop(); // ปิด Dialog
                    Navigator.of(context).pop(); // กลับหน้าหลัก
                  },
                  child: const Text(
                    'RETURN TO MENU',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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