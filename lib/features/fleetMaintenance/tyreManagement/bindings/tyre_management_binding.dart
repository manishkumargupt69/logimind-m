import 'package:get/get.dart';
import '../controllers/tyre_management_controller.dart';
import '../repositories/tyre_management_repository.dart';

class TyreManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TyreManagementRepository>(
      () => TyreManagementRepository(),
    );
    Get.lazyPut<TyreManagementController>(
      () => TyreManagementController(
        repository: Get.find<TyreManagementRepository>(),
      ),
    );
  }
}
