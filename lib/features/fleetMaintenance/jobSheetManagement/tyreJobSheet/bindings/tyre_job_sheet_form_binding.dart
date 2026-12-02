import 'package:get/get.dart';
import '../controllers/tyre_job_sheet_form_controller.dart';

class TyreJobSheetFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TyreJobSheetFormController>(() => TyreJobSheetFormController());
  }
}
