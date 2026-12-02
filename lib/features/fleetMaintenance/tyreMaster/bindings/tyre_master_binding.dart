import 'package:get/get.dart';
import '../controllers/tyre_master_controller.dart';
import '../repositories/tyre_master_repository.dart';

class TyreMasterBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TyreMasterRepository>()) {
      Get.lazyPut<TyreMasterRepository>(
        () => TyreMasterRepository(),
      );
    }
    Get.lazyPut<TyreMasterController>(
      () => TyreMasterController(),
    );
  }
}
