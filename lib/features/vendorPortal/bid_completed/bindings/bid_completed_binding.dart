import 'package:get/get.dart';
import '../controllers/bid_completed_controller.dart';
import '../repositories/bid_completed_repository.dart';

class BidCompletedBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<BidCompletedRepository>()) {
      Get.lazyPut<BidCompletedRepository>(() => BidCompletedRepository());
    }
    Get.lazyPut<BidCompletedController>(() => BidCompletedController());
  }
}
