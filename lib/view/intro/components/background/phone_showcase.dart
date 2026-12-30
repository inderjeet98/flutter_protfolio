import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'intro_scene.dart';
import 'mock_screens.dart';
import 'scene_timeline.dart';

/// The phone of the home background. Its screen changes each time the typed code is complete,
/// and the screen it replaces lifts out, floats away as a tilted card and fades.
///
/// Fills the box it is given and draws the phone in the middle of it. The floating cards are
/// drawn outside that box. Needs an [IntroScene] above it, and draws nothing without one.
class PhoneShowcase extends StatelessWidget {
  const PhoneShowcase({super.key, this.opacity = 1, this.drift = const Offset(1.05, -1.15)});

  /// Below 1 for a phone that sits behind text.
  final double opacity;

  /// Where a floating card ends up, in phone widths from the middle of the phone.
  final Offset drift;

  @override
  Widget build(BuildContext context) {
    final loop = IntroScene.maybeOf(context);
    if (loop == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(painter: _PhonePainter(loop: loop, opacity: opacity, drift: drift), size: Size.infinite),
      ),
    );
  }
}

/// The phone inside a box of [size], centred, or null when the box has no room for one.
///
/// It takes most of the box's width but stays small enough to read as background. The limit on
/// its width by the box's height is what keeps a card that floats up from the middle of the
/// box inside the box: change it together with the drift in [PhoneShowcase] and [cardPose].
Rect? phoneRectIn(Size size) {
  if (size.width < 76 || size.height < 120) return null;
  final width = math.min((size.width * 0.62).clamp(70.0, 190.0), size.height * 0.22);
  return Rect.fromCenter(center: size.center(Offset.zero), width: width, height: width * 2.05);
}

/// How a floating card sits at one moment of its life. Lengths are in phone widths, measured
/// from the middle of the phone's screen.
class CardPose {
  const CardPose({required this.centre, required this.scale, required this.angle, required this.opacity});

  final Offset centre;

  /// 1 is the size the screen has inside the phone.
  final double scale;
  final double angle;
  final double opacity;

  /// The upright box around the tilted card.
  Rect get bounds {
    final width = mockScreenSize.width / _phoneSize.width * scale;
    final height = mockScreenSize.height / _phoneSize.width * scale;
    final cos = math.cos(angle).abs();
    final sin = math.sin(angle).abs();
    return Rect.fromCenter(center: centre, width: width * cos + height * sin, height: width * sin + height * cos);
  }
}

/// Where [card] is, for a phone whose cards end up [drift] phone widths away.
///
/// The card lifts off the phone first, then glides away, slowing down, and fades over the second
/// half of its life. Every other card takes a steeper path, so two cards in the air never sit on
/// top of each other.
CardPose cardPose(FloatingCard card, Offset drift) {
  final odd = card.order.isOdd;
  final lift = Curves.easeOutBack.transform((card.progress / 0.10).clamp(0.0, 1.0));
  final glide = Curves.easeOutCubic.transform(((card.progress - 0.05) / 0.95).clamp(0.0, 1.0));
  final gone = Curves.easeInOut.transform(((card.progress - 0.35) / 0.65).clamp(0.0, 1.0));
  return CardPose(
    centre: Offset(drift.dx * (odd ? 0.6 : 1), drift.dy * (odd ? 1.2 : 1)) * glide,
    scale: (1 + 0.10 * lift) * (1 - 0.29 * glide), // ends at 0.78
    angle: (odd ? -0.12 : 0.2) * drift.dx.sign * glide,
    opacity: 1 - gone,
  );
}

// Everything below is drawn with the phone 100 wide and its top left at the origin; the canvas
// is scaled to the real size. That lets every paint and gradient be made once, not every frame.
const _phoneSize = Size(100, 205);
const _screenOrigin = Offset(5, 5);
final Offset _screenCentre = _screenOrigin + mockScreenSize.center(Offset.zero);

final RRect _body = RRect.fromRectAndRadius(Offset.zero & _phoneSize, const Radius.circular(17));
final RRect _screen = RRect.fromRectAndRadius(_screenOrigin & mockScreenSize, const Radius.circular(12.5));
final RRect _card = RRect.fromRectAndRadius(Offset.zero & mockScreenSize, const Radius.circular(12.5));
final RRect _island = RRect.fromLTRBR(38, 8.5, 62, 14.5, const Radius.circular(3));

const _screenColor = Color(0xFF070C20);
final ui.Shader _edge = ui.Gradient.linear(Offset.zero, Offset(_phoneSize.width, _phoneSize.height), const [Colors.pinkAccent, Colors.blue]);

final Paint _bodyFill = Paint()..color = const Color(0xFF03081A);
final Paint _islandFill = Paint()..color = const Color(0xFF000208);
final Paint _outline = Paint()
  ..shader = _edge
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1.6;
final Paint _cardOutline = Paint()
  ..shader = _edge
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1.2;
// The colours of these three change every frame, so they are set where they are used.
final Paint _glow = Paint()
  ..shader = _edge
  ..style = PaintingStyle.stroke
  ..strokeWidth = 5
  ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
final Paint _veil = Paint();
final Paint _fade = Paint();

class _PhonePainter extends CustomPainter {
  _PhonePainter({required this.loop, required this.opacity, required this.drift}) : super(repaint: loop);

  final Animation<double> loop;
  final double opacity;
  final Offset drift;

  @override
  void paint(Canvas canvas, Size size) {
    final phone = phoneRectIn(size);
    if (phone == null) return;
    final time = SceneTime.fromLoop(loop.value);

    canvas.save();
    canvas.translate(phone.left, phone.top);
    canvas.scale(phone.width / _phoneSize.width);
    if (opacity < 1) {
      _fade.color = Colors.white.withValues(alpha: opacity);
      canvas.saveLayer(_reach, _fade);
    }
    _paintPhone(canvas, time);
    for (final card in time.floatingCards) {
      _paintCard(canvas, card);
    }
    if (opacity < 1) canvas.restore();
    canvas.restore();
  }

  /// Everything the phone and its cards can cover, with room for the glow.
  Rect get _reach {
    var reach = _body.outerRect;
    for (final order in const [0, 1]) {
      final end = cardPose(FloatingCard(screen: 0, progress: 1, order: order), drift).bounds;
      reach = reach.expandToInclude(Rect.fromLTRB(end.left, end.top, end.right, end.bottom).scaled(_phoneSize.width).shift(_screenCentre));
    }
    return reach.inflate(24);
  }

  void _paintPhone(Canvas canvas, SceneTime time) {
    // The outline flares while the screens swap: the moment the code "runs".
    final flare = math.sin(math.pi * time.arrival);
    _glow.color = Colors.white.withValues(alpha: 0.35 + 0.55 * flare);
    canvas.drawRRect(_body, _glow);
    canvas.drawRRect(_body, _bodyFill);

    // The new screen slides up into place as the veil over it clears.
    final settled = Curves.easeOutCubic.transform(time.arrival);
    canvas.save();
    canvas.clipRRect(_screen);
    canvas.translate(_screenOrigin.dx, _screenOrigin.dy + (1 - settled) * 0.18 * mockScreenSize.height);
    paintMockScreen(canvas, time.screenInPhone);
    canvas.restore();
    if (settled < 1) {
      _veil.color = _screenColor.withValues(alpha: 1 - settled);
      canvas.drawRRect(_screen, _veil);
    }

    canvas.drawRRect(_island, _islandFill);
    canvas.drawRRect(_body, _outline);
  }

  void _paintCard(Canvas canvas, FloatingCard card) {
    final pose = cardPose(card, drift);
    final centre = _screenCentre + pose.centre * _phoneSize.width;

    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.rotate(pose.angle);
    canvas.scale(pose.scale);
    canvas.translate(-mockScreenSize.width / 2, -mockScreenSize.height / 2);

    _fade.color = Colors.white.withValues(alpha: 0.92 * pose.opacity);
    canvas.saveLayer(_card.outerRect.inflate(16), _fade);
    _glow.color = Colors.white.withValues(alpha: 0.45);
    canvas.drawRRect(_card, _glow);
    canvas.save();
    canvas.clipRRect(_card);
    paintMockScreen(canvas, card.screen);
    canvas.restore();
    canvas.drawRRect(_card, _cardOutline);
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(_PhonePainter oldDelegate) {
    return loop != oldDelegate.loop || opacity != oldDelegate.opacity || drift != oldDelegate.drift;
  }
}

extension on Rect {
  Rect scaled(double factor) => Rect.fromLTRB(left * factor, top * factor, right * factor, bottom * factor);
}
