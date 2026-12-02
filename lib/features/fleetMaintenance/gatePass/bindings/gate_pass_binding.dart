import 'package:get/get.dart';
import '../controllers/gate_pass_controller.dart';

class GatePassBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GatePassController>(() => GatePassController());
  }
}
