import 'package:get/get.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchedStn/controller/dispatched_stn_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchedStn/repository/dispatched_stn_repository.dart';

class DispatchedStnBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DispatchedStnRepository>(
      () => DispatchedStnRepository(),
    );
    Get.lazyPut<DispatchedStnController>(
      () => DispatchedStnController(
        repository: Get.find<DispatchedStnRepository>(),
      ),
    );
  }
}
