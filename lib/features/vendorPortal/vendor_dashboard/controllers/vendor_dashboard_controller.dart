import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/vendor_dashboard_model.dart';
import '../repositories/vendor_dashboard_repository.dart';

class VendorDashboardController extends GetxController {
  final VendorDashboardRepository _repository;

  VendorDashboardController({VendorDashboardRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<VendorDashboardRepository>()
                ? Get.find<VendorDashboardRepository>()
                : Get.put(VendorDashboardRepository()));

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final Rxn<VendorDashboardModel> dashboardData = Rxn<VendorDashboardModel>();

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      dashboardData.value = await _repository.fetchDashboardData();
    } catch (e) {
      debugPrint("Vendor Dashboard Error: $e");
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}
