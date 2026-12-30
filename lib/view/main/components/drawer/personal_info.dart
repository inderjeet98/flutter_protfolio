import 'package:flutter/material.dart';

import '../../../../res/constants.dart';
import 'header_info.dart';

class PersonalInfo extends StatelessWidget {
  const PersonalInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: defaultPadding / 2),
        AreaInfoText(title: 'Contact', text: '+91 9990945442'),
        AreaInfoText(title: 'Email', text: 'rrohilla98@gmail.com'),
        AreaInfoText(title: 'LinkedIn', text: '@inderjeet-rohilla'),
        AreaInfoText(title: 'Github', text: '@inderjeet98'),
        AreaInfoText(title: 'Location', text: 'New Delhi, India'),
        AreaInfoText(title: 'Languages', text: 'English, Hindi'),
        SizedBox(height: defaultPadding),
        Text('Skills', style: TextStyle(color: Colors.white)),
        SizedBox(height: defaultPadding),
      ],
    );
  }
}
