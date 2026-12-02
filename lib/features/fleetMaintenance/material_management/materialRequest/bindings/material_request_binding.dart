import 'package:get/get.dart';
import '../controllers/material_request_controller.dart';
import '../repositories/material_request_repository.dart';

class MaterialRequestBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MaterialRequestRepository>()) {
      Get.lazyPut<MaterialRequestRepository>(
        () => MaterialRequestRepository(),
      );
    }
    Get.lazyPut<MaterialRequestController>(
      () => MaterialRequestController(),
    );
  }
}
