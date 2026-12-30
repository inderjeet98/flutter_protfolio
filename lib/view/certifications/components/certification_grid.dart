import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../model/certificate_model.dart';
import '../../../res/constants.dart';
import '../../../view model/getx_controllers/certification_controller.dart';
import 'certificates_details.dart';

const _sidePadding = 30.0;

class CertificateGrid extends StatelessWidget {
  final int crossAxisCount;

  /// Width / height of a card's cell. A row grows taller than this when its text needs the room.
  final double ratio;
  CertificateGrid({super.key, this.crossAxisCount = 3, this.ratio = 1.3});
  final controller = Get.put(CertificationController());
  @override
  Widget build(BuildContext context) {
    final rowCount = (certificateList.length / crossAxisCount).ceil();
    return LayoutBuilder(builder: (context, constraints) {
      final cellWidth = (constraints.maxWidth - _sidePadding * 2) / crossAxisCount;
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
        itemCount: rowCount,
        itemBuilder: (context, row) {
          final first = row * crossAxisCount;
          // A grid would fix every card's height from its width, which cuts off a card whose
          // title or organization wraps onto more lines. Here the tallest card sets the row height.
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: cellWidth / ratio),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = first; index < first + crossAxisCount; index++)
                    Expanded(child: index < certificateList.length ? _card(index) : const SizedBox()),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _card(int index) {
    return Obx(() => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: defaultPadding, horizontal: defaultPadding),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(colors: [
              Colors.pinkAccent,
              Colors.blue,
            ]),
            boxShadow: [
              BoxShadow(
                color: Colors.pink,
                offset: const Offset(-2, 0),
                blurRadius: controller.hovers[index] ? 20 : 10,
              ),
              BoxShadow(
                color: Colors.blue,
                offset: const Offset(2, 0),
                blurRadius: controller.hovers[index] ? 20 : 10,
              ),
            ]),
        child: CertificateStack(index: index)));
  }
}
