import 'package:get/get.dart';
import '../controllers/vendor_team_form_controller.dart';
import '../repositories/vendor_team_repository.dart';

class VendorTeamFormBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<VendorTeamRepository>()) {
      Get.lazyPut<VendorTeamRepository>(() => VendorTeamRepository());
    }
    Get.delete<VendorTeamFormController>(force: true);
    Get.put<VendorTeamFormController>(VendorTeamFormController());
  }
}
