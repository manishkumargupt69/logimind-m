import 'package:get/get.dart';
import '../controllers/mechanic_assignment_controller.dart';
import '../repositories/mechanic_assignment_repository.dart';

class MechanicAssignmentBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MechanicAssignmentRepository>()) {
      Get.lazyPut<MechanicAssignmentRepository>(
        () => MechanicAssignmentRepository(),
      );
    }
    Get.lazyPut<MechanicAssignmentController>(
      () => MechanicAssignmentController(),
    );
  }
}
