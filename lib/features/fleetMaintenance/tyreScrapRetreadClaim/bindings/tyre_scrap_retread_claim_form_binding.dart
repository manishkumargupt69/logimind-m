import 'package:get/get.dart';
import '../controllers/tyre_scrap_retread_claim_form_controller.dart';

class TyreScrapRetreadClaimFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TyreScrapRetreadClaimFormController>(
      () => TyreScrapRetreadClaimFormController(),
    );
  }
}
