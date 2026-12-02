import 'package:get/get.dart';
import '../controllers/cn_tracking_controller.dart';
import '../repositories/cn_tracking_repository.dart';

class CnTrackingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CnTrackingRepository>()) {
      Get.lazyPut<CnTrackingRepository>(() => CnTrackingRepository());
    }
    Get.lazyPut<CnTrackingController>(() => CnTrackingController());
  }
}

