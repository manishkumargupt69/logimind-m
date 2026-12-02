import 'package:get/get.dart';
import '../controllers/material_issue_controller.dart';
import '../repositories/material_issue_repository.dart';

class MaterialIssueBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MaterialIssueRepository>()) {
      Get.lazyPut<MaterialIssueRepository>(() => MaterialIssueRepository());
    }
    Get.lazyPut<MaterialIssueController>(() => MaterialIssueController());
  }
}
