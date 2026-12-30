/// The five app screens the home background's phone shows, drawn rather than photographed so
/// they match the site's pink and blue glow, stay sharp at any size and add nothing to download.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// Every screen is drawn at this size, with its top left at the origin. Scale the canvas to fit.
const Size mockScreenSize = Size(90, 195);

const _pink = Color(0xFFFF4081);
const _blue = Color(0xFF2196F3);
const _white = Color(0xFFFFFFFF);

final Paint _background = Paint()..color = const Color(0xFF070C20);
final Paint _surface = Paint()..color = const Color(0xFF121A3A);
final Paint _faint = Paint()..color = _white.withValues(alpha: 0.12);
final Paint _soft = Paint()..color = _white.withValues(alpha: 0.22);
final Paint _text = Paint()..color = _white.withValues(alpha: 0.38);
final Paint _bright = Paint()..color = _white.withValues(alpha: 0.72);
final Paint _label = Paint()..color = _white.withValues(alpha: 0.9);
final Paint _pinkTint = Paint()..color = _pink.withValues(alpha: 0.35);
final Paint _blueTint = Paint()..color = _blue.withValues(alpha: 0.35);
final Paint _blueFill = Paint()..color = _blue.withValues(alpha: 0.8);
final Paint _softLine = Paint()
  ..color = _white.withValues(alpha: 0.22)
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1;

// One pink-to-blue sweep across the whole screen, so every accent takes the colour of where it sits.
final ui.Shader _sweep = ui.Gradient.linear(Offset.zero, Offset(mockScreenSize.width, 0), const [_pink, _blue]);
final Paint _accent = Paint()..shader = _sweep;
final Paint _accentLine = Paint()
  ..shader = _sweep
  ..style = PaintingStyle.stroke
  ..strokeWidth = 2;

/// Draws app screen [index]: 0 login, 1 chat, 2 dashboard, 3 shop, 4 profile.
void paintMockScreen(Canvas canvas, int index) {
  canvas.drawRect(Offset.zero & mockScreenSize, _background);
  switch (index % 5) {
    case 0:
      _login(canvas);
    case 1:
      _chat(canvas);
    case 2:
      _dashboard(canvas);
    case 3:
      _shop(canvas);
    default:
      _profile(canvas);
  }
}

// Text is drawn as a rounded bar: at this size real words would only be noise.
void _bar(Canvas canvas, double x, double y, double width, double height, Paint paint) {
  canvas.drawRRect(RRect.fromLTRBR(x, y, x + width, y + height, Radius.circular(height / 2)), paint);
}

void _box(Canvas canvas, double x, double y, double width, double height, double radius, Paint paint) {
  canvas.drawRRect(RRect.fromLTRBR(x, y, x + width, y + height, Radius.circular(radius)), paint);
}

void _dot(Canvas canvas, double x, double y, double radius, Paint paint) {
  canvas.drawCircle(Offset(x, y), radius, paint);
}

void _login(Canvas canvas) {
  _dot(canvas, 45, 44, 13, _accent); // logo
  _dot(canvas, 45, 44, 5.5, _background);
  _bar(canvas, 27, 68, 36, 5, _bright);
  _bar(canvas, 20, 78, 50, 3, _text);
  _box(canvas, 10, 94, 70, 16, 5, _softLine); // email
  _bar(canvas, 16, 100.2, 30, 3.6, _text);
  _box(canvas, 10, 115, 70, 16, 5, _softLine); // password
  for (var i = 0; i < 6; i++) {
    _dot(canvas, 18 + i * 5.5, 123, 1.5, _text);
  }
  _box(canvas, 10, 140, 70, 16, 8, _accent); // sign in
  _bar(canvas, 33, 146.2, 24, 3.6, _label);
  _bar(canvas, 24, 168, 42, 3, _faint);
}

void _chat(Canvas canvas) {
  _dot(canvas, 14, 19, 6.5, _accent); // who you are talking to
  _bar(canvas, 25, 14.5, 30, 4.2, _bright);
  _bar(canvas, 25, 22, 18, 3, _text);
  canvas.drawRect(const Rect.fromLTWH(0, 31, 90, 0.8), _faint);
  _box(canvas, 8, 39, 46, 13, 6, _surface); // their messages on the left, yours on the right
  _bar(canvas, 13, 44, 30, 3, _text);
  _box(canvas, 34, 57, 48, 13, 6, _accent);
  _bar(canvas, 39, 62, 34, 3, _label);
  _box(canvas, 8, 75, 56, 21, 6, _surface);
  _bar(canvas, 13, 80.5, 44, 3, _text);
  _bar(canvas, 13, 87.5, 28, 3, _text);
  _box(canvas, 44, 101, 38, 13, 6, _accent);
  _bar(canvas, 49, 106, 24, 3, _label);
  _box(canvas, 8, 119, 40, 13, 6, _surface);
  _bar(canvas, 13, 124, 26, 3, _text);
  _box(canvas, 8, 137, 22, 11, 5.5, _surface); // typing…
  for (var i = 0; i < 3; i++) {
    _dot(canvas, 14 + i * 5, 142.5, 1.4, _text);
  }
  _box(canvas, 6, 172, 62, 15, 7.5, _softLine); // message box and send
  _bar(canvas, 13, 178, 26, 3, _faint);
  _dot(canvas, 79, 179.5, 7.5, _accent);
}

void _dashboard(Canvas canvas) {
  _bar(canvas, 8, 15, 34, 5, _bright); // greeting
  _bar(canvas, 8, 24.5, 48, 3, _text);
  _dot(canvas, 77, 20, 6.5, _soft);
  _box(canvas, 8, 36, 74, 58, 8, _surface); // the week as a bar chart
  _bar(canvas, 14, 42, 22, 3.4, _text);
  const heights = [16.0, 27.0, 20.0, 34.0, 24.0, 38.0];
  for (var i = 0; i < heights.length; i++) {
    _box(canvas, 15 + i * 11, 87 - heights[i], 6, heights[i], 3, _accent);
  }
  for (final x in const [8.0, 47.0]) {
    _box(canvas, x, 100, 35, 30, 7, _surface); // two stat tiles
    _dot(canvas, x + 27, 108, 3.5, x == 8 ? _pinkTint : _blueTint);
    _bar(canvas, x + 5, 106, 13, 5, _bright);
    _bar(canvas, x + 5, 119, 20, 3, _text);
  }
  for (var i = 0; i < 3; i++) {
    final y = 138 + i * 17.0; // recent activity
    _dot(canvas, 14, y + 6, 5, _soft);
    _bar(canvas, 24, y + 2, 36, 3.5, _text);
    _bar(canvas, 24, y + 8.5, 22, 3, _faint);
    _bar(canvas, 68, y + 4, 12, 4, _blueFill);
  }
}

void _shop(Canvas canvas) {
  _box(canvas, 8, 12, 74, 14, 7, _surface); // search
  canvas.drawCircle(const Offset(16, 19), 3, _softLine);
  _bar(canvas, 23, 17.3, 28, 3.4, _text);
  _bar(canvas, 8, 32, 20, 8, _accent); // categories
  _bar(canvas, 31, 32, 22, 8, _surface);
  _bar(canvas, 56, 32, 18, 8, _surface);
  for (var i = 0; i < 4; i++) {
    final x = i.isEven ? 8.0 : 47.0; // products, two to a row
    final y = i < 2 ? 46.0 : 108.0;
    _box(canvas, x, y, 35, 56, 7, _surface);
    _box(canvas, x + 4, y + 4, 27, 28, 5, i == 0 || i == 3 ? _pinkTint : _blueTint);
    _bar(canvas, x + 4, y + 37, 22, 3.4, _text);
    _bar(canvas, x + 4, y + 45, 12, 4.4, _bright);
    _dot(canvas, x + 28, y + 47, 4, _accent);
  }
  canvas.drawRect(const Rect.fromLTWH(0, 171, 90, 0.8), _faint); // tabs
  _bar(canvas, 8, 179.5, 15, 6.5, _accent);
  for (final x in const [38.0, 58.0, 78.0]) {
    _dot(canvas, x, 182.8, 3, _soft);
  }
}

void _profile(Canvas canvas) {
  canvas.drawCircle(const Offset(45, 38), 17, _accentLine); // photo
  _dot(canvas, 45, 38, 13.5, _surface);
  _dot(canvas, 45, 34.5, 4.5, _soft);
  canvas.drawArc(const Rect.fromLTWH(38, 42, 14, 14), math.pi, math.pi, true, _soft);
  _bar(canvas, 27, 62, 36, 5, _bright); // name
  _bar(canvas, 33, 71, 24, 3, _text);
  for (final x in const [17.0, 45.0, 73.0]) {
    _bar(canvas, x - 7, 84, 14, 5, _bright); // posts, followers, following
    _bar(canvas, x - 9, 92.5, 18, 3, _faint);
  }
  for (var i = 0; i < 4; i++) {
    final y = 108 + i * 20.0; // settings, each with a switch
    final on = i != 2;
    _box(canvas, 8, y, 74, 16, 6, _surface);
    _bar(canvas, 14, y + 6.2, i.isEven ? 34 : 26, 3.6, _text);
    _bar(canvas, 63, y + 4, 14, 8, on ? _accent : _soft);
    _dot(canvas, on ? 73 : 67, y + 8, 3, _label);
  }
}
