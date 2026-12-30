import 'package:get/get.dart';

import '../../model/project_model.dart';

class ProjectController extends GetxController {
  // One entry per project card, so adding a project never runs past the list.
  RxList<bool> hovers = List<bool>.filled(projectList.length, false).obs;

  onHover(int index, bool value) {
    hovers[index] = value;
  }
}
