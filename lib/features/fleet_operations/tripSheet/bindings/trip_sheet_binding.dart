import 'package:get/get.dart';
import '../repositories/trip_sheet_repository.dart';
import '../controllers/trip_sheet_controller.dart';

class TripSheetBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TripSheetRepository>()) {
      Get.lazyPut<TripSheetRepository>(() => TripSheetRepository());
    }
    Get.lazyPut<TripSheetController>(() => TripSheetController());
  }
}
