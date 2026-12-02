import 'package:get/get.dart';
import '../controllers/trace_tyre_controller.dart';
import '../repositories/trace_tyre_repository.dart';

class TraceTyreBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TraceTyreRepository>()) {
      Get.lazyPut<TraceTyreRepository>(
        () => TraceTyreRepository(),
      );
    }
    Get.lazyPut<TraceTyreController>(
      () => TraceTyreController(),
    );
  }
}
