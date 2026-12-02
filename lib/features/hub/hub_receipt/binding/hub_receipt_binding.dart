import 'package:get/get.dart';
import '../controller/hub_receipt_controller.dart';

class HubReceiptBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HubReceiptController>(() => HubReceiptController());
  }
}
