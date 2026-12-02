import 'package:get/get.dart';
import '../controllers/vendor_team_controller.dart';
import '../repositories/vendor_team_repository.dart';

class VendorTeamBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<VendorTeamRepository>()) {
      Get.lazyPut<VendorTeamRepository>(() => VendorTeamRepository());
    }
    Get.lazyPut<VendorTeamController>(() => VendorTeamController());
  }
}
