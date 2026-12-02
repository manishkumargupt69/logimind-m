import 'package:get/get.dart';
import '../controllers/consolidation_controller.dart';
import '../repositories/consolidation_repository.dart';

class ConsolidationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsolidationRepository>(() => ConsolidationRepository());
    Get.lazyPut<ConsolidationController>(
      () => ConsolidationController(
        repository: Get.find<ConsolidationRepository>(),
      ),
    );
  }
}
