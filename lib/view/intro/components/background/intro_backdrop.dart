import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'code_typer.dart';
import 'floating_words.dart';
import 'phone_showcase.dart';

/// What moves behind the home screen: code typing itself and, on mobile widths, a small phone
/// beside the picture. On wider screens the phone is placed by the home screen's own row, in
/// the free space next to the text.
///
/// Fills its parent, never takes a tap, and needs an IntroScene above it.
class IntroBackdrop extends StatelessWidget {
  const IntroBackdrop({super.key, this.codeFont});

  /// The font of the typed code. The site uses JetBrains Mono, fetched by google_fonts; tests
  /// pass a plain style because they cannot fetch it.
  final TextStyle? codeFont;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: LayoutBuilder(builder: (context, constraints) {
          final size = constraints.biggest;
          // 700 is where the home screen drops its side menu and stacks the picture over the text.
          final mobile = size.width <= 700;
          final font = codeFont ?? GoogleFonts.jetBrainsMono();
          final top = mobile ? 12.0 : math.max(14.0, size.height * 0.03);
          final phoneBox = math.min(360.0, size.height * 0.55);
          return Stack(
            children: [
              // All over the page, and under the code, which stays sharp where a word passes it.
              Positioned.fill(
                child: FloatingWords(
                  style: font.copyWith(fontSize: mobile ? 12 : 18, height: 1.2),
                  opacity: mobile ? 0.26 : 0.40,
                  // On wider screens the headline, description and button are left of the middle,
                  // from about 150 above the middle of the page to 210 below it. On mobile they
                  // are spread down the page, so there the words are faint everywhere instead.
                  quietArea: mobile ? null : Rect.fromLTRB(size.width * 0.10 + 50, size.height / 2 - 150, size.width * 0.10 + 620, size.height / 2 + 210),
                ),
              ),
              Positioned(
                // In line with the left edge of the headline.
                left: mobile ? size.width * 0.06 : size.width * 0.10 + 60,
                top: top,
                child: CodeTyper(
                  style: font.copyWith(fontSize: mobile ? 10.5 : (size.width < 1080 ? 12 : 13), height: 1.5),
                  // On mobile the code runs behind the text all the way down, so all of it is faint.
                  opacity: mobile ? 0.18 : 0.42,
                  // On wider screens the headline starts about 150 above the middle of the page.
                  dimBelow: mobile ? null : size.height / 2 - 150 - top,
                ),
              ),
              if (mobile)
                // To the right of the picture, the only space that is free on every phone, and
                // level with it: IntroBody puts the picture, 200 high, 6% of the window's height down.
                Positioned(
                  right: -16,
                  top: MediaQuery.sizeOf(context).height * 0.06 + 100 - phoneBox / 2,
                  width: 150,
                  height: phoneBox,
                  child: const PhoneShowcase(opacity: 0.6, drift: Offset(-0.45, 0.8)),
                ),
            ],
          );
        }),
      ),
    );
  }
}
