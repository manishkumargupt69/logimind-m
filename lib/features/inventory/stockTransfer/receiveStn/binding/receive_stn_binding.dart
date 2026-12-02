import 'package:get/get.dart';
import 'package:transportation/features/inventory/stockTransfer/receiveStn/controller/receive_stn_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/receiveStn/repositories/receive_stn_repository.dart';

class ReceiveStnBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReceiveStnRepository>(
      () => ReceiveStnRepository(),
    );
    Get.lazyPut<ReceiveStnController>(
      () => ReceiveStnController(
        repository: Get.find<ReceiveStnRepository>(),
      ),
    );
  }
}
