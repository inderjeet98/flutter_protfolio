import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../model/project_model.dart';

class ProjectLinks extends StatelessWidget {
  final int index;
  final bool isPlayStoreLink;
  final bool isAppStoreLink;
  final bool isBothStoresLink;
  const ProjectLinks({super.key, required this.index, required this.isPlayStoreLink, required this.isAppStoreLink, required this.isBothStoresLink});
  @override
  Widget build(BuildContext context) {
    final project = projectList[index];
    final hasLink = project.link.isNotEmpty;
    final label = project.note.isNotEmpty ? project.note : 'Check on ${isPlayStoreLink ? 'Playstore' : isAppStoreLink ? 'App Store' : isBothStoresLink ? 'Playstore & Appstore' : 'Github'}';
    // Same height as a row with link buttons, so cards without a link line up with the rest.
    final rowHeight = kMinInteractiveDimension + Theme.of(context).visualDensity.baseSizeAdjustment.dy;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: rowHeight),
      child: Row(children: [
        Expanded(
            child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white), overflow: TextOverflow.ellipsis, maxLines: 2, softWrap: true)),

          // icons
          if (!hasLink)
            const SizedBox.shrink()
          else if (isBothStoresLink) ...[
            IconButton(onPressed: () => launchUrl(Uri.parse(project.link)), icon: SvgPicture.asset('assets/icons/playstore.svg', width: 20, height: 20)),
            IconButton(onPressed: () => launchUrl(Uri.parse(project.secondLink)), icon: SvgPicture.asset('assets/icons/app_store_logo.svg', width: 20, height: 20))
          ] else
            IconButton(
                onPressed: () => launchUrl(Uri.parse(project.link)),
                icon: isPlayStoreLink
                    ? SvgPicture.asset('assets/icons/playstore.svg', width: 20, height: 20)
                    : isAppStoreLink
                        ? SvgPicture.asset('assets/icons/app_store_logo.svg', width: 20, height: 20)
                        : SvgPicture.asset('assets/icons/github.svg'))
        ])),
        if (hasLink) TextButton(onPressed: () => launchUrl(Uri.parse(project.link)), child: const Text('Read More>>', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 10)))
      ]),
    );
  }
}
