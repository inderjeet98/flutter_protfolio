import 'package:flutter/material.dart';
import 'package:flutter_portfolio/view%20model/responsive.dart';
import 'package:flutter_portfolio/view/intro/components/background/intro_backdrop.dart';
import 'package:flutter_portfolio/view/intro/components/background/intro_scene.dart';
import 'package:flutter_portfolio/view/intro/components/intro_body.dart';
import 'package:flutter_portfolio/view/intro/components/side_menu_button.dart';
import 'package:flutter_portfolio/view/intro/components/social_media_list.dart';

class Introduction extends StatelessWidget {
  const Introduction({super.key, this.codeFont});

  /// The font of the code typing in the background. Only tests set it; see [IntroBackdrop.codeFont].
  final TextStyle? codeFont;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The scene keeps the typed code and the phone in step. The backdrop is first in the
      // stack, so the page is drawn over it. The page is aligned, not stretched, so that it is
      // laid out exactly as it was without a stack: on mobile widths it is only as tall as its
      // content and starts at the top.
      body: IntroScene(
        child: Stack(
          fit: StackFit.expand,
          children: [
            IntroBackdrop(codeFont: codeFont),
            Align(alignment: Alignment.topLeft, child: _content(context)),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: MediaQuery.sizeOf(context).width * 0.01,
        ),
        if (!Responsive.isLargeMobile(context))
          MenuButton(
            onTap: () => Scaffold.of(context).openDrawer(),
          ),
        SizedBox(
          width: MediaQuery.sizeOf(context).width * 0.02,
        ),
        if (!Responsive.isLargeMobile(context)) const SocialMediaIconList(),
        SizedBox(
          width: MediaQuery.sizeOf(context).width * 0.07,
        ),
        const Expanded(
          child: IntroBody(),
        ),
      ],
    );
  }
}
