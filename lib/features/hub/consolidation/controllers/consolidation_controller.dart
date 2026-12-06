import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import '../../shared/widgets/hub_deps_dialog.dart';
import '../models/consolidation_model.dart';
import '../repositories/consolidation_repository.dart';

class ConsolidationController extends GetxController implements HubDepsHandler {
  late final ConsolidationRepository _repository;

  ConsolidationController({ConsolidationRepository? repository}) {
    _repository = repository ??
        (Get.isRegistered<ConsolidationRepository>()
            ? Get.find<ConsolidationRepository>()
            : ConsolidationRepository());
  }

  // Storage / User Login Branch
  final RxString storageBranchId = ''.obs;
  final RxString storageBranchName = ''.obs;

  // Dropdown 1: Single Location (Logged in user's branch by default)
  final RxString selectedLocationId = ''.obs;
  final RxString selectedLocationName = ''.obs;
  final RxMap<String, dynamic> selectedLocationData = <String, dynamic>{}.obs;

  // Dropdown 2: Multi-select Next Locations
  final RxList<String> selectedNextLocationIds = <String>[].obs;
  final RxList<dynamic> selectedNextLocationsData = <dynamic>[].obs;

  // Data Observables
  final RxList<ConsolidationGc> gcsList = <ConsolidationGc>[].obs;
  final RxList<ConsolidationNextLocation> availableNextLocations = <ConsolidationNextLocation>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;

  // Tab & Search
  final RxInt selectedTabIndex = 0.obs; // 0 = All/Eligible, 1 = Scanned
  final TextEditingController searchController = TextEditingController();
  final RxString searchFilter = ''.obs;

  // Track scanned and selected GHU IDs
  final RxSet<String> scannedGhuIds = <String>{}.obs;
  final RxSet<String> selectedGhuIds = <String>{}.obs;
  final RxSet<String> undoneGhuIds = <String>{}.obs;
  final RxBool isScanning = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadInitialBranch();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> _loadInitialBranch() async {
    try {
      final branchId = await StorageHelper.getSelectedBranchId();
      final branchName = await StorageHelper.getSelectedBranch();

      if (branchId != null && branchId.isNotEmpty) {
        storageBranchId.value = branchId;
        if (branchName != null) {
          storageBranchName.value = branchName;
        }

        selectedLocationId.value = branchId;
        selectedLocationName.value = branchName ?? '';

        // Fetch location details from API to populate dropdown object correctly
        final response = await _repository.searchLocation(
          {
            "filters": {"id": branchId},
            "select": {"id": true, "nameCode": true, "branchName": true, "branchCode": true}
          },
        );

        if (response != null && response['status'] == 'success') {
          final dataList = response['data']?['data'] as List?;
          if (dataList != null && dataList.isNotEmpty) {
            final match = dataList.firstWhere(
              (element) => element['id']?.toString() == branchId,
              orElse: () => dataList[0],
            );
            onLocationSelected(match);
          }
        }
      } else {
        // Fallback: Default to first available branch for the user
        final response = await _repository.searchLocation(getLocationPayload());

        if (response != null && response['status'] == 'success') {
          final dataList = response['data']?['data'] as List?;
          if (dataList != null && dataList.isNotEmpty) {
            onLocationSelected(dataList[0]);
          }
        }
      }
    } catch (e) {
      debugPrint("Error loading user branch: $e");
    }
  }

  Map<String, dynamic> getLocationPayload() {
    return {
      "sortBy": "nameCode",
      "sortOrder": "asc",
      "select": {"id": true, "nameCode": true, "branchName": true, "branchCode": true}
    };
  }

  Map<String, dynamic> getNextLocationPayload() {
    return {
      "sortBy": "nameCode",
      "sortOrder": "asc",
      "select": {"id": true, "nameCode": true, "branchName": true, "branchCode": true}
    };
  }

  void onLocationSelected(dynamic data) {
    if (data == null) {
      selectedLocationData.clear();
      selectedLocationId.value = '';
      selectedLocationName.value = '';
      gcsList.clear();
      scannedGhuIds.clear();
      selectedGhuIds.clear();
      undoneGhuIds.clear();
      return;
    }
    final map = Map<String, dynamic>.from(data);
    selectedLocationData.value = map;
    selectedLocationId.value = map['id']?.toString() ?? '';
    selectedLocationName.value = map['nameCode']?.toString() ?? map['branchName']?.toString() ?? '';

    if (selectedLocationId.value.isNotEmpty && selectedNextLocationIds.isNotEmpty) {
      fetchBranchGcs(showWarningIfEmpty: false);
    } else {
      gcsList.clear();
      scannedGhuIds.clear();
      selectedGhuIds.clear();
      undoneGhuIds.clear();
    }
  }

  void onNextLocationsSelected(List<dynamic> optionsData) {
    selectedNextLocationsData.value = List<dynamic>.from(optionsData);
    final ids = optionsData
        .map((e) => e is Map ? e['id']?.toString() : e?.toString())
        .whereType<String>()
        .toList();
    selectedNextLocationIds.assignAll(ids);

    if (selectedLocationId.value.isNotEmpty && selectedNextLocationIds.isNotEmpty) {
      fetchBranchGcs(showWarningIfEmpty: false);
    } else {
      gcsList.clear();
      scannedGhuIds.clear();
      selectedGhuIds.clear();
      undoneGhuIds.clear();
    }
  }

  void resetData() {
    selectedNextLocationIds.clear();
    selectedNextLocationsData.clear();
    gcsList.clear();
    scannedGhuIds.clear();
    selectedGhuIds.clear();
    undoneGhuIds.clear();
    availableNextLocations.clear();
    searchController.clear();
    searchFilter.value = '';
    selectedTabIndex.value = 0;
  }

  Future<void> fetchBranchGcs({bool showWarningIfEmpty = true}) async {
    if (selectedLocationId.value.isEmpty) {
      if (showWarningIfEmpty) {
        SnackbarHelper.showWarning('please_select_current_location'.tr, title: 'Warning');
      }
      return;
    }

    if (selectedNextLocationIds.isEmpty) {
      gcsList.clear();
      scannedGhuIds.clear();
      selectedGhuIds.clear();
      undoneGhuIds.clear();
      if (showWarningIfEmpty) {
        SnackbarHelper.showWarning('please_select_next_location'.tr, title: 'Warning');
      }
      return;
    }

    try {
      isLoading.value = true;

      final payload = <String, dynamic>{
        "branchId": selectedLocationId.value,
      };

      if (selectedNextLocationIds.isNotEmpty) {
        payload["nextLocationIds"] = selectedNextLocationIds.toList();
        payload["nextLocationId"] = selectedNextLocationIds.first;
      }

      final response = await _repository.fetchBranchGcs(payload);

      if (response != null && response['status'] == 'success') {
        final dataJson = response['data'];
        if (dataJson != null) {
          final dataObj = ConsolidationData.fromJson(dataJson);
          gcsList.assignAll(dataObj.gcs);
          availableNextLocations.assignAll(dataObj.availableNextLocations);

          scannedGhuIds.clear();
          // Update scanned state from API response if pre-flagged and not locally undone
          for (final gc in gcsList) {
            for (final detail in gc.details) {
              if (undoneGhuIds.contains(detail.id)) {
                detail.scan = false;
              } else if (detail.scan) {
                scannedGhuIds.add(detail.id);
                selectedGhuIds.remove(detail.id);
              }
            }
          }
        }
      } else {
        SnackbarHelper.showWarning(response?['message'] ?? 'no_gcs_found_criteria'.tr, title: 'Warning');
      }
    } catch (e) {
      debugPrint("Error fetching consolidation GCs: $e");
      SnackbarHelper.showError('${'failed_to_load_details'.tr}: ${e.toString()}', title: 'Error');
    } finally {
      isLoading.value = false;
    }
  }

  void toggleGhuSelection(ConsolidationGhuDetail detail) {
    if (selectedGhuIds.contains(detail.id)) {
      selectedGhuIds.remove(detail.id);
    } else {
      selectedGhuIds.add(detail.id);
    }
  }

  Future<bool> scanItems(List<ConsolidationGhuDetail> details) async {
    if (details.isEmpty || isScanning.value) return false;

    try {
      isScanning.value = true;

      final items = details
          .map((d) => {
                "docNumber": d.parentGcNumber ?? '',
                "packageNumber": d.displayPackageNumber,
              })
          .toList();

      final payload = {
        "scanPurpose": "consolidation",
        "items": items,
      };

      final response = await _repository.scanItems(payload);

      if (response != null && response['status'] == 'success') {
        SnackbarHelper.showSuccess(response['message'] ?? 'scan_completed_success'.tr, title: 'Success');
        for (final d in details) {
          d.scan = true;
          scannedGhuIds.add(d.id);
          selectedGhuIds.remove(d.id);
          undoneGhuIds.remove(d.id);
        }
        await fetchBranchGcs(showWarningIfEmpty: false);
        return true;
      } else {
        SnackbarHelper.showError(response?['message'] ?? 'failed_to_scan_ghu'.tr, title: 'Error');
        return false;
      }
    } catch (e) {
      debugPrint("Error scanning GHU(s): $e");
      SnackbarHelper.showError('${'failed_to_scan_ghu'.tr}: ${e.toString()}', title: 'Error');
      return false;
    } finally {
      isScanning.value = false;
    }
  }

  Future<void> scanSelectedGhus() async {
    final selectedDetails = allGhus
        .where((d) => !d.scan && selectedGhuIds.contains(d.id))
        .toList();

    if (selectedDetails.isEmpty) {
      SnackbarHelper.showWarning('please_select_at_least_one_ghu'.tr, title: 'Warning');
      return;
    }

    await scanItems(selectedDetails);
  }

  Future<void> scanSingleGhu(ConsolidationGhuDetail detail) async {
    if (detail.scan) return;
    await scanItems([detail]);
  }

  Future<bool> scanByBarcode(String code) async {
    final cleanCode = code.trim().toLowerCase();
    if (cleanCode.isEmpty) return false;

    final matchedDetails = <ConsolidationGhuDetail>[];

    for (final gc in gcsList) {
      bool gcMatch = gc.gcNumber.toLowerCase() == cleanCode ||
          (gc.docNumber != null && gc.docNumber!.toLowerCase() == cleanCode) ||
          gc.gcId.toLowerCase() == cleanCode;

      for (final detail in gc.details) {
        bool ghuMatch = detail.displayPackageNumber.toLowerCase() == cleanCode ||
            detail.ghuCode.toLowerCase() == cleanCode ||
            detail.ghuid.toLowerCase() == cleanCode ||
            detail.id.toLowerCase() == cleanCode ||
            (detail.ghuSrNo != null && detail.ghuSrNo!.toLowerCase() == cleanCode) ||
            detail.labelSerials.any((s) => s.toLowerCase() == cleanCode);

        if ((gcMatch || ghuMatch) && !detail.scan) {
          matchedDetails.add(detail);
        }
      }
    }

    if (matchedDetails.isNotEmpty) {
      return await scanItems(matchedDetails);
    } else {
      SnackbarHelper.showWarning('no_matching_ghu_found'.trParams({'code': code}), title: 'Warning');
      return false;
    }
  }

  void toggleGhuScanStatus(ConsolidationGhuDetail detail) {
    if (!detail.scan) {
      scanSingleGhu(detail);
    } else {
      undoScanGhu(detail);
    }
  }

  void undoScanGhu(ConsolidationGhuDetail detail) {
    detail.scan = false;
    scannedGhuIds.remove(detail.id);
    selectedGhuIds.remove(detail.id);
    undoneGhuIds.add(detail.id);

    for (final gc in gcsList) {
      if (gc.details.contains(detail)) {
        gc.scan = gc.details.isNotEmpty && gc.details.every((d) => d.scan);
      }
    }

    gcsList.refresh();
  }

  // Direct Scan by Text Input
  void directScanInput() {
    final code = searchController.text.trim();
    if (code.isEmpty) return;
    searchController.clear();
    searchFilter.value = '';
    scanByBarcode(code);
  }

  // Flat list of all GHU details across all GCs
  List<ConsolidationGhuDetail> get allGhus {
    final list = <ConsolidationGhuDetail>[];
    for (final gc in gcsList) {
      list.addAll(gc.details);
    }
    return list;
  }

  // Filtered GHUs list based on Tab index and search filter
  List<ConsolidationGhuDetail> get filteredGhus {
    final query = searchFilter.value.trim().toLowerCase();

    return allGhus.where((detail) {
      final matchesSearch = query.isEmpty ||
          detail.displayPackageNumber.toLowerCase().contains(query) ||
          detail.ghuCode.toLowerCase().contains(query) ||
          detail.ghuName.toLowerCase().contains(query) ||
          (detail.ghuDescription != null && detail.ghuDescription!.toLowerCase().contains(query)) ||
          (detail.ghuSrNo != null && detail.ghuSrNo!.toLowerCase().contains(query)) ||
          detail.labelSerials.any((s) => s.toLowerCase().contains(query)) ||
          (detail.parentGcNumber != null && detail.parentGcNumber!.toLowerCase().contains(query));

      if (!matchesSearch) return false;

      if (selectedTabIndex.value == 0) {
        // Tab 0: Eligible GHUs (detail.scan == false)
        return !detail.scan;
      } else {
        // Tab 1: Scanned GHUs (detail.scan == true)
        return detail.scan;
      }
    }).toList();
  }

  // Summary Metrics
  int get totalGhusCount => allGhus.length;
  int get scannedGhusCount => allGhus.where((d) => d.scan).length;
  int get eligibleGhusCount => allGhus.where((d) => !d.scan).length;
  int get selectedEligibleCount => allGhus.where((d) => !d.scan && selectedGhuIds.contains(d.id)).length;

  int get totalGcsCount => gcsList.length;
  int get scannedGcsCount => gcsList.where((gc) => gc.scan || (gc.details.isNotEmpty && gc.details.every((d) => d.scan))).length;

  num get totalWeight => allGhus.fold(0, (sum, d) => sum + d.unitWeight);
  num get totalVolume => allGhus.fold(0, (sum, d) => sum + d.unitVolume);

  num get eligibleWeight => allGhus.where((d) => !d.scan).fold(0, (sum, d) => sum + d.unitWeight);
  num get eligibleVolume => allGhus.where((d) => !d.scan).fold(0, (sum, d) => sum + d.unitVolume);

  num get scannedWeight => allGhus.where((d) => d.scan).fold(0, (sum, d) => sum + d.unitWeight);
  num get scannedVolume => allGhus.where((d) => d.scan).fold(0, (sum, d) => sum + d.unitVolume);

  num get totalWeightKg => allGhus.fold(0, (sum, d) => sum + d.baseUnitWeightKg);
  num get totalVolumeCft => allGhus.fold(0, (sum, d) => sum + d.baseUnitVolumeCft);

  num get eligibleWeightKg => allGhus.where((d) => !d.scan).fold(0, (sum, d) => sum + d.baseUnitWeightKg);
  num get eligibleVolumeCft => allGhus.where((d) => !d.scan).fold(0, (sum, d) => sum + d.baseUnitVolumeCft);

  num get scannedWeightKg => allGhus.where((d) => d.scan).fold(0, (sum, d) => sum + d.baseUnitWeightKg);
  num get scannedVolumeCft => allGhus.where((d) => d.scan).fold(0, (sum, d) => sum + d.baseUnitVolumeCft);

  Future<void> submitConsolidation() async {
    // Filter GCs and details to include strictly ONLY scanned GHUs
    final scannedGcsPayload = gcsList
        .where((gc) => gc.details.any((d) => d.scan))
        .map((gc) {
          final gcJson = gc.toJson();
          gcJson['details'] = gc.details
              .where((d) => d.scan)
              .map((d) => d.toJson())
              .toList();
          return gcJson;
        })
        .toList();

    if (scannedGcsPayload.isEmpty) {
      SnackbarHelper.showWarning('please_scan_at_least_one_to_consolidate'.tr, title: 'Warning');
      return;
    }

    try {
      isSubmitting.value = true;

      final payload = {
        "branchId": selectedLocationId.value,
        "nextLocationIds": selectedNextLocationIds,
        "gcs": scannedGcsPayload,
      };

      final response = await _repository.submitConsolidation(payload);

      if (response != null && (response['status'] == 'success' || response['status'] == 200)) {
        showCommonDialog(
          title: 'success'.tr,
          message: response['message'] ?? 'freight_consolidated_success'.tr,
          isError: false,
          confirmText: 'OK'.tr,
          onConfirm: () => fetchBranchGcs(),
        );
      } else {
        SnackbarHelper.showError(response?['message'] ?? 'failed_to_complete_consolidation'.tr, title: 'Error');
      }
    } catch (e) {
      debugPrint("Error submitting consolidation: $e");
      SnackbarHelper.showError('${'failed_to_complete_consolidation'.tr}: ${e.toString()}', title: 'Error');
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Hits POST https://dev.jivonex.com/api/deps/by-cn/{cnId} with {"ghuSerialNo": packageNumber}
  Future<Map<String, dynamic>?> fetchDepsByCn(String cnId, String packageNumber) async {
    return await _repository.fetchDepsByCn(cnId, packageNumber: packageNumber);
  }

  /// Hits https://dev.jivonex.com/api/hubCNInv/damage
  Future<bool> submitDamageIncident({
    required String cnId,
    required String docNumber,
    required String packageNumber,
    required String damageRemark,
    required String damageType,
    required String damageSeverity,
    required DateTime incidentDateTime,
    required String depsType,
    List<File> files = const [],
  }) async {
    try {
      final response = await _repository.submitDamageIncident(
        cnId: cnId,
        docNumber: docNumber,
        packageNumber: packageNumber,
        damageRemark: damageRemark,
        damageType: damageType,
        damageSeverity: damageSeverity,
        incidentDateTime: incidentDateTime,
        depsType: depsType,
        files: files,
      );

      if (response != null &&
          (response['status'] == 'success' ||
              response['statusCode'] == 200 ||
              response['code'] == 200)) {
        final msg = response['message']?.toString() ?? 'Document Damage Mark successfully.';
        SnackbarHelper.showSuccess(msg, title: 'Success');

        // Update local GHU detail if found
        for (final gc in gcsList) {
          for (final d in gc.details) {
            if (d.displayPackageNumber == packageNumber || d.ghuCode == packageNumber) {
              d.damage = true;
              d.depsCount += 1;
            }
          }
        }
        gcsList.refresh();

        // Refresh branch GCs in background
        fetchBranchGcs(showWarningIfEmpty: false);
        return true;
      } else {
        final msg = response?['message']?.toString() ?? 'Failed to submit damage incident.';
        SnackbarHelper.showError(msg, title: 'Error');
        return false;
      }
    } catch (e) {
      debugPrint("ConsolidationController.submitDamageIncident error: $e");
      SnackbarHelper.showError('Error submitting damage incident: $e', title: 'Error');
      return false;
    }
  }
}
