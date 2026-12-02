import 'package:get/get.dart';
import '../controllers/order_visibility_controller.dart';
import '../repositories/order_visibility_repository.dart';

class OrderVisibilityBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OrderVisibilityRepository>()) {
      Get.lazyPut<OrderVisibilityRepository>(() => OrderVisibilityRepository());
    }
    Get.lazyPut<OrderVisibilityController>(() => OrderVisibilityController());
  }
}
