import 'package:get/get.dart';
import '../repositories/tracking_repository.dart';
import '../controllers/tracking_controller.dart';

class TrackingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TrackingRepository>(() => TrackingRepository(), fenix: true);
    Get.lazyPut<TrackingController>(() => TrackingController(), fenix: true);
  }
}
