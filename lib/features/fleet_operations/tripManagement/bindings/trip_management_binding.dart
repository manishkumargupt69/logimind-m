import 'package:get/get.dart';
import '../controllers/trip_management_controller.dart';
import '../repositories/trip_management_repository.dart';

class TripManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TripManagementRepository>(() => TripManagementRepository());
    Get.lazyPut<TripManagementController>(() => TripManagementController());
  }
}
