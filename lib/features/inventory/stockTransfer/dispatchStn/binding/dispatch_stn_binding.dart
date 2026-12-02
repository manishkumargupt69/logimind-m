import 'package:get/get.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/controller/dispatch_stn_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/repository/dispatch_stn_repository.dart';

class DispatchStnBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DispatchStnRepository>(
      () => DispatchStnRepository(),
    );
    Get.lazyPut<DispatchStnController>(
      () => DispatchStnController(
        repository: Get.find<DispatchStnRepository>(),
      ),
    );
  }
}
