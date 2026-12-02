import 'package:get/get.dart';
import 'package:transportation/features/systemUtilities/aiUtility/controllers/ai_utility_controller.dart';
import 'package:transportation/features/systemUtilities/aiUtility/repository/ai_utility_repository.dart';

class AiUtilityBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AiUtilityRepository>(() => AiUtilityRepository());
    Get.lazyPut<AiUtilityController>(
      () => AiUtilityController(repository: Get.find<AiUtilityRepository>()),
    );
  }
}
