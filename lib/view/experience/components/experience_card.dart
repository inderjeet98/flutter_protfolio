import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../model/experience_model.dart';
import '../../../res/constants.dart';
import '../../../view model/getx_controllers/experience_controller.dart';

class ExperienceCard extends StatelessWidget {
  ExperienceCard({super.key, required this.experience, required this.index});

  final Experience experience;

  /// Position of this card in [ExperienceController.hovers].
  final int index;
  final controller = Get.put(ExperienceController());

  @override
  Widget build(BuildContext context) {
    return Obx(() => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(vertical: defaultPadding * 0.6, horizontal: defaultPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(colors: [Colors.pinkAccent, Colors.blue]),
            boxShadow: [
              BoxShadow(color: Colors.pink, offset: const Offset(-2, 0), blurRadius: controller.hovers[index] ? 20 : 10),
              BoxShadow(color: Colors.blue, offset: const Offset(2, 0), blurRadius: controller.hovers[index] ? 20 : 10),
            ],
          ),
          child: InkWell(
            onHover: (value) => controller.onHover(index, value),
            onTap: () {},
            borderRadius: BorderRadius.circular(30),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(defaultPadding),
              decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(30)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The dates sit on the right, and drop under the title when the card is narrow.
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 2,
                      children: [
                        Text(
                          experience.title,
                          style: Theme.of(context).textTheme.titleMedium!.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        Text(experience.period, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('${experience.organization}  ·  ${experience.location}', style: const TextStyle(color: Colors.amber)),
                  const SizedBox(height: 10),
                  Text(experience.description, style: const TextStyle(color: Colors.grey, height: 1.5)),
                ],
              ),
            ),
          ),
        ));
  }
}
