import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../res/constants.dart';
import '../../view model/getx_controllers/experience_controller.dart';
import '../../view model/responsive.dart';
import '../projects/components/title_text.dart';
import 'components/experience_list.dart';

class ExperienceView extends StatelessWidget {
  ExperienceView({super.key});
  final controller = Get.put(ExperienceController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (Responsive.isLargeMobile(context)) const SizedBox(height: defaultPadding),
          const TitleText(prefix: 'Work', title: 'Experience'),
          const SizedBox(height: defaultPadding),
          const Expanded(child: ExperienceList()),
        ],
      ),
    );
  }
}
