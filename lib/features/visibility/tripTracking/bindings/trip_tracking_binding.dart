import 'package:get/get.dart';
import '../controllers/trip_tracking_controller.dart';
import '../repositories/trip_tracking_repository.dart';

class TripTrackingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TripTrackingRepository>()) {
      Get.lazyPut<TripTrackingRepository>(() => TripTrackingRepository());
    }
    Get.lazyPut<TripTrackingController>(() => TripTrackingController());
  }
}
