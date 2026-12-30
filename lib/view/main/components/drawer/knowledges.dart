import 'package:flutter/material.dart';

import 'knowledge.dart';

class Knowledges extends StatelessWidget {
  const Knowledges({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Text('Knowledge', style: TextStyle(color: Colors.white)),
        ),
        KnowledgeText(knowledge: 'Flutter, Dart, GetX, Android, Flutter Web'),
        KnowledgeText(knowledge: 'Apple, iOS, APNs push notifications'),
        KnowledgeText(knowledge: 'Offline sync, Camera and location'),
        KnowledgeText(knowledge: 'App Store and Google Play Store releases'),
        KnowledgeText(knowledge: 'Node.js, REST APIs, Prisma, MySQL, Redis'),
        KnowledgeText(knowledge: 'Firebase, AWS, GCP'),
        KnowledgeText(knowledge: 'Angular, React-Native, HTML, CSS'),
        KnowledgeText(knowledge: 'Claude Code, AI code review, Test writing'),
        KnowledgeText(knowledge: 'Team management, Work planning, Team building'),
        KnowledgeText(knowledge: 'Git, Github, Blender, 3d-Model'),
        Divider(),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Text('Interests', style: TextStyle(color: Colors.white)),
        ),
        KnowledgeText(knowledge: 'Game development'),
        KnowledgeText(knowledge: 'Photography and videography'),
        KnowledgeText(knowledge: '3D modelling'),
      ],
    );
  }
}
