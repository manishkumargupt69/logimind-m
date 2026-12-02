import 'package:get/get.dart';
import '../controllers/cn_details_controller.dart';
import '../repositories/cn_repository.dart';

class CnBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CnRepository>(() => CnRepository());
    Get.lazyPut<CnDetailsController>(() => CnDetailsController());
  }
}
