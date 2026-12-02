import 'package:get/get.dart';
import '../controllers/last_work_item_complete_controller.dart';
import '../repositories/last_work_item_complete_repository.dart';

class LastWorkItemCompleteBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<LastWorkItemCompleteRepository>()) {
      Get.lazyPut<LastWorkItemCompleteRepository>(
        () => LastWorkItemCompleteRepository(),
      );
    }
    Get.lazyPut<LastWorkItemCompleteController>(
      () => LastWorkItemCompleteController(),
    );
  }
}
