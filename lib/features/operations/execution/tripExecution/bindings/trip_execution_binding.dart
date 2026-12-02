import 'package:get/get.dart';
import '../controllers/trip_execution_controller.dart';
import '../repositories/trip_execution_repository.dart';

class TripExecutionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TripExecutionRepository>(() => TripExecutionRepository());
    Get.lazyPut<TripExecutionController>(() => TripExecutionController());
  }
}
