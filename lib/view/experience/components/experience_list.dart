import 'package:flutter/material.dart';

import '../../../model/experience_model.dart';
import '../../../res/constants.dart';
import 'experience_card.dart';

class ExperienceList extends StatelessWidget {
  const ExperienceList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      children: [
        for (var i = 0; i < experienceList.length; i++) _Centered(child: ExperienceCard(experience: experienceList[i], index: i)),
        _Centered(
          child: Padding(
            padding: const EdgeInsets.only(left: defaultPadding * 2, top: defaultPadding, bottom: defaultPadding / 4),
            child: Text('Education', style: Theme.of(context).textTheme.titleLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
        for (var i = 0; i < educationList.length; i++) _Centered(child: ExperienceCard(experience: educationList[i], index: experienceList.length + i)),
        const SizedBox(height: defaultPadding),
      ],
    );
  }
}

/// Keeps the cards at a readable width on wide screens.
class _Centered extends StatelessWidget {
  const _Centered({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
