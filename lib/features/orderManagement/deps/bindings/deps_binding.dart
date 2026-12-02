import 'package:get/get.dart';
import '../controllers/deps_controller.dart';
import '../repositories/deps_repository.dart';

class DepsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DepsRepository>(() => DepsRepository());
    Get.lazyPut<DepsController>(() => DepsController());
  }
}
