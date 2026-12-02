import 'package:get/get.dart';
import '../controllers/de_consolidation_controller.dart';
import '../repositories/de_consolidation_repository.dart';

class DeConsolidationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DeConsolidationRepository>(() => DeConsolidationRepository());
    Get.lazyPut<DeConsolidationController>(
      () => DeConsolidationController(
        repository: Get.find<DeConsolidationRepository>(),
      ),
    );
  }
}
