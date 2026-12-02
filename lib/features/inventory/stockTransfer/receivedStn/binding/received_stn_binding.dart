import 'package:get/get.dart';
import 'package:transportation/features/inventory/stockTransfer/receivedStn/controller/received_stn_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/receivedStn/repositories/received_stn_repository.dart';

class ReceivedStnBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReceivedStnRepository>(
      () => ReceivedStnRepository(),
    );
    Get.lazyPut<ReceivedStnController>(
      () => ReceivedStnController(
        repository: Get.find<ReceivedStnRepository>(),
      ),
    );
  }
}
