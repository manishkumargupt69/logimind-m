import 'package:get/get.dart';
import '../controller/vendor_equipment_controller.dart';
import '../repositories/vendor_equipment_repository.dart';

class VendorEquipmentBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<VendorEquipmentRepository>()) {
      Get.lazyPut<VendorEquipmentRepository>(() => VendorEquipmentRepository());
    }
    Get.lazyPut<VendorEquipmentController>(() => VendorEquipmentController());
  }
}
