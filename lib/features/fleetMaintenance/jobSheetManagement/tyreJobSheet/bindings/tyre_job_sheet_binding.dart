import 'package:get/get.dart';
import '../controllers/tyre_job_sheet_controller.dart';

class TyreJobSheetBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TyreJobSheetController>(() => TyreJobSheetController());
  }
}
