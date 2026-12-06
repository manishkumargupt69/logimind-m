import 'package:get/get.dart';
import '../controllers/mechanic_work_transfer_controller.dart';
import '../repositories/mechanic_work_transfer_repository.dart';

class MechanicWorkTransferBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MechanicWorkTransferRepository>(
      () => MechanicWorkTransferRepository(),
    );
    Get.lazyPut<MechanicWorkTransferController>(
      () => MechanicWorkTransferController(
        repository: Get.find<MechanicWorkTransferRepository>(),
      ),
    );
  }
}
