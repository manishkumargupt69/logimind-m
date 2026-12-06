import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/uom_enums.dart';
import 'package:transportation/core/services/uom/uom_service.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';

class DefaultUomController extends GetxController {
  final UomService _uomService = Get.isRegistered<UomService>()
      ? Get.find<UomService>()
      : Get.put(UomService(), permanent: true);

  final Rx<WeightUnit> selectedWeightUnit = WeightUnit.ton.obs;
  final Rx<VolumeUnit> selectedVolumeUnit = VolumeUnit.cft.obs;
  final Rx<DistanceUnit> selectedDistanceUnit = DistanceUnit.km.obs;

  final RxBool isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    initValues();
  }

  void initValues() {
    selectedWeightUnit.value = _uomService.selectedWeightUnit.value;
    selectedVolumeUnit.value = _uomService.selectedVolumeUnit.value;
    selectedDistanceUnit.value = _uomService.selectedDistanceUnit.value;
  }

  void setWeightUnit(WeightUnit unit) {
    selectedWeightUnit.value = unit;
  }

  void setVolumeUnit(VolumeUnit unit) {
    selectedVolumeUnit.value = unit;
  }

  void setDistanceUnit(DistanceUnit unit) {
    selectedDistanceUnit.value = unit;
  }

  void resetToDefaults() {
    selectedWeightUnit.value = WeightUnit.ton;
    selectedVolumeUnit.value = VolumeUnit.cft;
    selectedDistanceUnit.value = DistanceUnit.km;
    SnackbarHelper.showInfo('Reset to system default UOM values');
  }

  void cancel() {
    initValues();
    Get.back();
  }

  Future<void> submit() async {
    try {
      isSubmitting.value = true;
      await _uomService.updatePreferences(
        weightUnit: selectedWeightUnit.value,
        volumeUnit: selectedVolumeUnit.value,
        distanceUnit: selectedDistanceUnit.value,
      );
      SnackbarHelper.showSuccess('Default UOM updated successfully');
      Get.back();
    } catch (e) {
      debugPrint("Error saving default UOM: $e");
      SnackbarHelper.showError('Failed to save UOM settings: $e');
    } finally {
      isSubmitting.value = false;
    }
  }
}
