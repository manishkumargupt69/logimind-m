import 'package:get/get.dart';
import 'package:transportation/features/hub/consignmentInventory/controllers/consignment_inventory_controller.dart';
import 'package:transportation/features/hub/consignmentInventory/repositories/consignment_inventory_repository.dart';

class ConsignmentInventoryBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ConsignmentInventoryRepository>()) {
      Get.lazyPut<ConsignmentInventoryRepository>(
        () => ConsignmentInventoryRepository(),
        fenix: true,
      );
    }
    Get.lazyPut<ConsignmentInventoryController>(
      () => ConsignmentInventoryController(),
    );
  }
}

