import 'package:get/get.dart';
import '../controllers/tripPlanningController.dart';
import '../repositories/trip_planning_repository.dart';

class TripPlanningBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TripPlanningRepository>()) {
      Get.lazyPut<TripPlanningRepository>(
        () => TripPlanningRepository(),
        fenix: true,
      );
    }
    Get.lazyPut<TripPlanningController>(() => TripPlanningController());
  }
}