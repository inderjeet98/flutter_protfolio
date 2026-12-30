import 'package:flutter/material.dart';

import 'scene_timeline.dart';

/// Runs the loop that the home background's typed code and its phone both follow, so they stay
/// in step, and hands it to them through [maybeOf].
class IntroScene extends StatefulWidget {
  const IntroScene({super.key, required this.child});

  final Widget child;

  /// The loop: 0 to 1 over all the scenes, again and again. Read it with [SceneTime.fromLoop].
  /// Null when there is no [IntroScene] above [context].
  static Animation<double>? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_IntroSceneScope>()?.loop;
  }

  @override
  State<IntroScene> createState() => _IntroSceneState();
}

class _IntroSceneState extends State<IntroScene> with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (sceneCount * sceneSeconds * 1000).round()),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Visitors who asked their device for less motion get one still frame.
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _loop.value = stillPosition / sceneCount;
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _IntroSceneScope(loop: _loop, child: widget.child);
}

class _IntroSceneScope extends InheritedWidget {
  const _IntroSceneScope({required this.loop, required super.child});

  final Animation<double> loop;

  @override
  bool updateShouldNotify(_IntroSceneScope oldWidget) => loop != oldWidget.loop;
}
