import 'package:get/get.dart';

import '../../model/experience_model.dart';

class ExperienceController extends GetxController {
  // One entry per card: the jobs first, then the education entries.
  RxList<bool> hovers = List<bool>.filled(experienceList.length + educationList.length, false).obs;

  onHover(int index, bool value) {
    hovers[index] = value;
  }
}
