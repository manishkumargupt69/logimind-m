import 'package:get/get.dart';
import '../controllers/on_hand_inventory_details_controllers.dart';
import '../repositories/on_hand_inventory_details_repository.dart';

class OnHandInventoryBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OnHandInventoryRepository>()) {
      Get.lazyPut<OnHandInventoryRepository>(
        () => OnHandInventoryRepository(),
      );
    }
    Get.lazyPut<OnHandInventoryController>(() => OnHandInventoryController());
  }
}
