import 'package:get/get.dart';
import '../controllers/vendor_dashboard_controller.dart';
import '../repositories/vendor_dashboard_repository.dart';

class VendorDashboardBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<VendorDashboardRepository>()) {
      Get.lazyPut<VendorDashboardRepository>(() => VendorDashboardRepository());
    }
    Get.lazyPut<VendorDashboardController>(() => VendorDashboardController());
  }
}
