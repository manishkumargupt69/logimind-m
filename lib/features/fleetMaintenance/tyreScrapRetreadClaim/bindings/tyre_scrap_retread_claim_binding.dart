import 'package:get/get.dart';
import '../controllers/tyre_scrap_retread_claim_controller.dart';

class TyreScrapRetreadClaimBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TyreScrapRetreadClaimController>(
      () => TyreScrapRetreadClaimController(),
    );
  }
}
