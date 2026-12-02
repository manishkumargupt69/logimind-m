import 'package:get/get.dart';
import '../controllers/gsrn_controller.dart';
import '../repositories/gsrn_repository.dart';

class GsRnBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<GsRnRepository>()) {
      Get.lazyPut<GsRnRepository>(() => GsRnRepository());
    }
    Get.lazyPut<GsRnController>(() => GsRnController());
  }
}
