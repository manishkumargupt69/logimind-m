import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/uom_enums.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';

class UomService extends GetxService {
  static UomService get to => Get.find<UomService>();
  static UomService? get maybeTo =>
      Get.isRegistered<UomService>() ? Get.find<UomService>() : null;

  final Rx<WeightUnit> selectedWeightUnit = WeightUnit.ton.obs;
  final Rx<VolumeUnit> selectedVolumeUnit = VolumeUnit.cft.obs;
  final Rx<DistanceUnit> selectedDistanceUnit = DistanceUnit.km.obs;
  final RxBool isLoaded = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadPreferences();
  }

  Future<void> loadPreferences() async {
    try {
      final savedWeight = await StorageHelper.getDefaultWeightUom();
      selectedWeightUnit.value = WeightUnit.fromCode(savedWeight, fallback: WeightUnit.ton);

      final savedVolume = await StorageHelper.getDefaultVolumeUom();
      selectedVolumeUnit.value = VolumeUnit.fromCode(savedVolume, fallback: VolumeUnit.cft);

      final savedDistance = await StorageHelper.getDefaultDistanceUom();
      selectedDistanceUnit.value = DistanceUnit.fromCode(savedDistance, fallback: DistanceUnit.km);
    } catch (e) {
      debugPrint("Error loading UOM preferences: $e");
    } finally {
      isLoaded.value = true;
    }
  }

  Future<void> updatePreferences({
    WeightUnit? weightUnit,
    VolumeUnit? volumeUnit,
    DistanceUnit? distanceUnit,
  }) async {
    if (weightUnit != null) {
      selectedWeightUnit.value = weightUnit;
      await StorageHelper.saveDefaultWeightUom(weightUnit.code);
    }
    if (volumeUnit != null) {
      selectedVolumeUnit.value = volumeUnit;
      await StorageHelper.saveDefaultVolumeUom(volumeUnit.code);
    }
    if (distanceUnit != null) {
      selectedDistanceUnit.value = distanceUnit;
      await StorageHelper.saveDefaultDistanceUom(distanceUnit.code);
    }
  }

  Future<void> resetToDefaults() async {
    await updatePreferences(
      weightUnit: WeightUnit.ton,
      volumeUnit: VolumeUnit.cft,
      distanceUnit: DistanceUnit.km,
    );
  }

  // ================= WEIGHT CONVERSION =================

  /// Converts a numeric weight from [fromUom] (defaults to KG) into [toUnit] (defaults to selectedWeightUnit).
  double convertWeight(num? value, {String? fromUom, WeightUnit? toUnit}) {
    if (value == null || value == 0) return 0.0;
    final source = WeightUnit.fromIncomingUom(fromUom, fallback: WeightUnit.kg);
    final target = toUnit ?? selectedWeightUnit.value;

    // 1. Convert source to base KG
    final baseKg = value * source.toBaseKg;
    // 2. Convert base KG to target unit
    return baseKg * target.fromBaseKg;
  }

  /// Formats weight with thousands separators and appends the unit symbol.
  String formatWeight(
    num? value, {
    String? fromUom,
    WeightUnit? toUnit,
    bool includeUnit = true,
    int decimalPlaces = 2,
  }) {
    final converted = convertWeight(value, fromUom: fromUom, toUnit: toUnit);
    final target = toUnit ?? selectedWeightUnit.value;
    final pattern = decimalPlaces > 0
        ? '#,##0.${'0' * decimalPlaces}'
        : '#,##0';
    final formatted = NumberFormat(pattern).format(converted);
    return includeUnit ? '$formatted ${target.symbol}' : formatted;
  }

  // ================= VOLUME CONVERSION =================

  /// Converts a numeric volume from [fromUom] (defaults to CFT) into [toUnit] (defaults to selectedVolumeUnit).
  double convertVolume(num? value, {String? fromUom, VolumeUnit? toUnit}) {
    if (value == null || value == 0) return 0.0;
    final source = VolumeUnit.fromIncomingUom(fromUom, fallback: VolumeUnit.cft);
    final target = toUnit ?? selectedVolumeUnit.value;

    // 1. Convert source to base CFT
    final baseCft = value * source.toBaseCft;
    // 2. Convert base CFT to target unit
    return baseCft * target.fromBaseCft;
  }

  /// Formats volume with thousands separators and appends the unit symbol.
  String formatVolume(
    num? value, {
    String? fromUom,
    VolumeUnit? toUnit,
    bool includeUnit = true,
    int decimalPlaces = 2,
  }) {
    final converted = convertVolume(value, fromUom: fromUom, toUnit: toUnit);
    final target = toUnit ?? selectedVolumeUnit.value;
    final pattern = decimalPlaces > 0
        ? '#,##0.${'0' * decimalPlaces}'
        : '#,##0';
    final formatted = NumberFormat(pattern).format(converted);
    return includeUnit ? '$formatted ${target.symbol}' : formatted;
  }

  // ================= DISTANCE CONVERSION =================

  /// Converts a numeric distance from [fromUom] (defaults to KM) into [toUnit] (defaults to selectedDistanceUnit).
  double convertDistance(num? value, {String? fromUom, DistanceUnit? toUnit}) {
    if (value == null || value == 0) return 0.0;
    final source = DistanceUnit.fromIncomingUom(fromUom, fallback: DistanceUnit.km);
    final target = toUnit ?? selectedDistanceUnit.value;

    // 1. Convert source to base KM
    final baseKm = value * source.toBaseKm;
    // 2. Convert base KM to target unit
    return baseKm * target.fromBaseKm;
  }

  /// Formats distance with thousands separators and appends the unit symbol.
  String formatDistance(
    num? value, {
    String? fromUom,
    DistanceUnit? toUnit,
    bool includeUnit = true,
    int decimalPlaces = 2,
  }) {
    final converted = convertDistance(value, fromUom: fromUom, toUnit: toUnit);
    final target = toUnit ?? selectedDistanceUnit.value;
    final pattern = decimalPlaces > 0
        ? '#,##0.${'0' * decimalPlaces}'
        : '#,##0';
    final formatted = NumberFormat(pattern).format(converted);
    return includeUnit ? '$formatted ${target.symbol}' : formatted;
  }
}
