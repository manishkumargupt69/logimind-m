import 'package:get/get.dart';
import 'package:transportation/features/hub/hub_loading/controller/hub_loading_controller.dart';

class HubLoadingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HubLoadingController>(() => HubLoadingController());
  }
}
