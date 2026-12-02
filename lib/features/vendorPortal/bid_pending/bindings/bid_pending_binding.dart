import 'package:get/get.dart';
import '../controllers/bid_pending_controller.dart';
import '../repositories/bid_pending_repository.dart';

class BidPendingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<BidPendingRepository>()) {
      Get.lazyPut<BidPendingRepository>(() => BidPendingRepository());
    }
    Get.lazyPut<BidPendingController>(() => BidPendingController());
  }
}
