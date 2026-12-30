import 'dart:io';

import 'package:flutter/services.dart';

/// Loads Roboto from the Flutter SDK, so text in a test is as wide as it is on the site.
/// Without it every letter is a full-width square and the home screen cannot fit a phone.
Future<void> loadRealFonts() async {
  final fonts = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto');
  for (final file in ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf', 'Roboto-Black.ttf']) {
    roboto.addFont(File('$fonts/$file').readAsBytes().then((bytes) => ByteData.view(bytes.buffer)));
  }
  await roboto.load();
}
