import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedAboutMeDescriptionText extends StatelessWidget {
  const AnimatedAboutMeDescriptionText({super.key, required this.start, required this.end});
  final double start;
  final double end;
  @override
  Widget build(BuildContext context) {
    // Wraps to the screen on phones instead of running off the right edge.
    final width = math.min(460.0, MediaQuery.sizeOf(context).width * 0.85);
    return TweenAnimationBuilder(
      tween: Tween(begin: start, end: end),
      duration: const Duration(milliseconds: 200),
      builder: (context, value, child) {
        return SizedBox(
          width: width,
          child: Text(
            "Hello! I'm a Flutter developer with 5+ years of experience building Android, iOS and web apps from one codebase, with Node.js back ends. "
            "I built KVS Samvaad – Parent Connect end to end for Kendriya Vidyalaya Sangathan, and it is now live on Google Play and the App Store. "
            "I use Claude Code daily for coding, code review and tests.\n"
            "\nLet's build something amazing together!",
            style: TextStyle(color: Colors.grey, wordSpacing: 2, fontSize: value),
          ),
        );
      },
    );
  }
}
