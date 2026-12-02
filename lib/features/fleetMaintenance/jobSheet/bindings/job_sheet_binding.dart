import 'package:get/get.dart';
import 'package:transportation/features/fleetMaintenance/jobSheet/controllers/job_sheet_controller.dart';
import '../repositories/job_sheet_repository.dart';

class JobSheetBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobSheetRepository>(() => JobSheetRepository(), fenix: true);
    Get.lazyPut<JobSheetController>(() => JobSheetController());
  }
}