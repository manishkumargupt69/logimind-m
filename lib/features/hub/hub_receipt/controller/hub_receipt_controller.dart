import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';

import 'package:transportation/features/hub/hub_receipt/model/hub_receipt_model.dart';

class HubReceiptController extends GetxController {
  final ApiService _api = ApiService();
  final RxString storageBranchId = ''.obs;

  // Observables for items
  final RxList<GcDetail> scannedItems = <GcDetail>[].obs;
  final RxList<GcDetail> eligibleItems = <GcDetail>[].obs;
  final RxBool isLoading = false.obs;

  // UI state for tabs
  final RxInt selectedTabIndex = 0.obs;

  // Track matched items after scanning
  final RxSet<String> selectedGhuIds = <String>{}.obs;
  final RxMap<String, String> matchedGhus = <String, String>{}.obs;
  final RxMap<String, bool> isScanning = <String, bool>{}.obs;

  // Search
  final TextEditingController ghuSearchController = TextEditingController();
  final RxString searchFilter = ''.obs;

  // Observables for fields
  final RxString selectedLocationId = ''.obs;
  final RxString selectedLocationName = ''.obs;
  final RxString selectedBranchName = ''.obs;
  
  final RxString selectedTripId = ''.obs;
  final RxString vehicleNumber = ''.obs;
  final RxString driverName = ''.obs;
  
  final RxString selectedNextLocationId = ''.obs;
  final RxString currentDateTime = ''.obs;

  // For pre-filling dropdowns
  final RxMap<String, dynamic> selectedLocationData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> selectedTripData = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _initDateTime();
    _loadStorageData();
  }

  void _initDateTime() {
    currentDateTime.value = DateFormat('dd-MMM-yyyy HH:mm').format(DateTime.now());
  }

  Future<void> _loadStorageData() async {
    final branchId = await StorageHelper.getSelectedBranchId();
    if (branchId != null) {
      storageBranchId.value = branchId;
      try {
        final response = await _api.postJson(Endpoints.searchLocation(), getLocationPayload());
        if (response != null && response['status'] == 'success') {
          final data = response['data']?['data'] as List?;
          if (data != null && data.length == 1) {
            onLocationSelected(data[0]);
          }
        }
      } catch (e) {
        debugPrint("Error auto-setting location: $e");
      }
    }
  }

  // Payloads
  Map<String, dynamic> getLocationPayload() {
    return {
      "filters": storageBranchId.value.isNotEmpty ? {"id": storageBranchId.value} : {},
      "select": {"id": true, "nameCode": true,"branchName":true}
    };
  }

  Map<String, dynamic> getTripPayload() {
    String searchName = selectedBranchName.value;
    
    return {
      "filters": {
        "OR": [
          { "destination": { "contains": searchName } },
          { "via": { "contains": searchName } }
        ]
      },
      "select": {"id": true, "tripNumber": true, "vehicleNumber": true, "driverName": true}
    };
  }

  Map<String, dynamic> getNextLocationPayload() {
    return {
      "sortBy": "nameCode",
      "sortOrder": "asc",
      "select": {"id": true, "nameCode": true}
    };
  }

  // Selection Handlers
  void onLocationSelected(dynamic data) {
    selectedLocationData.value = Map<String, dynamic>.from(data);
    selectedLocationId.value = data['id'] ?? '';
    selectedLocationName.value = data['nameCode'] ?? '';
    selectedBranchName.value = data['branchName'] ?? '';
    
    // Reset dependent fields when Location changes
    selectedTripId.value = '';
    selectedTripData.clear();
    vehicleNumber.value = '';
    driverName.value = '';
  }

  void onTripSelected(dynamic data) {
    selectedTripData.value = Map<String, dynamic>.from(data);
    selectedTripId.value = data['id'] ?? '';
    vehicleNumber.value = data['vehicleNumber'] ?? 'N/A';
    driverName.value = data['driverName'] ?? 'N/A';
  }

  void onNextLocationSelected(dynamic data) {
    selectedNextLocationId.value = data['id'] ?? '';
  }

  void clearFilters() {
    selectedTripId.value = '';
    selectedTripData.clear();
    vehicleNumber.value = '';
    driverName.value = '';
    
    selectedNextLocationId.value = '';

    _initDateTime();
  }

  void search() async {
    if (selectedTripId.value.isEmpty) {
      Get.snackbar('Error', 'Please select a Trip',
          backgroundColor: Colors.red.withValues(alpha: 0.1));
      return;
    }

    isLoading.value = true;
    matchedGhus.clear(); // Clear matches on new search
    selectedGhuIds.clear(); // Clear selections
    searchFilter.value = '';
    ghuSearchController.clear();

    try {
      final payload = <String, dynamic>{
        "tripId": selectedTripId.value,
      };

      if (selectedNextLocationId.value.isNotEmpty) {
        payload["nextLocationId"] = {
          "in": [selectedNextLocationId.value]
        };
      }

      debugPrint("Search Hub Receipt GCs Payload: ${jsonEncode(payload)}");

      final response = await _api.postJson(Endpoints.hubReceiptTripGcs(), payload);
      if (response != null && response['status'] == 'success') {
        final hubData = HubReceiptResponse.fromJson(response['data']);
        
        // Update trip info from response if available
        if (hubData.trip != null) {
          vehicleNumber.value = hubData.trip!.vehicleNumber ?? vehicleNumber.value;
          driverName.value = hubData.trip!.driverName ?? driverName.value;
        }

        final allDetails = <GcDetail>[];
        for (var gc in hubData.gcs ?? []) {
          if (gc.details != null) {
            allDetails.addAll(gc.details!);
          }
        }

        eligibleItems.assignAll(allDetails.where((item) => item.status == 'Eligible').toList());
        scannedItems.assignAll(allDetails.where((item) => item.status == 'Scanned' || item.status == 'Damaged').toList());
      } else {
        eligibleItems.clear();
        scannedItems.clear();
      }
    } catch (e) {
      debugPrint("Error searching GCs: $e");
      Get.snackbar('Error', 'Failed to load items', backgroundColor: Colors.red.withValues(alpha: 0.1));
    } finally {
      isLoading.value = false;
    }
  }

  List<GcDetail> get filteredEligibleItems {
    if (searchFilter.value.isEmpty) return eligibleItems;
    return eligibleItems.where((item) {
      final code = (item.ghuCode ?? '').toLowerCase();
      final num = (item.gcNumber ?? '').toLowerCase();
      final search = searchFilter.value.toLowerCase();
      return code.contains(search) || num.contains(search);
    }).toList();
  }

  void toggleSelection(String id) {
    if (selectedGhuIds.contains(id)) {
      selectedGhuIds.remove(id);
    } else {
      selectedGhuIds.add(id);
    }
  }

  void onSearchIconPressed() {
    final code = ghuSearchController.text.trim();
    if (code.isEmpty) return;

    // Find the item and select it
    final index = eligibleItems.indexWhere((item) => (item.ghuCode ?? '').trim() == code);
    if (index != -1) {
      final item = eligibleItems[index];
      matchedGhus[item.id!] = code;
      if (!selectedGhuIds.contains(item.id)) {
        selectedGhuIds.add(item.id!);
      }
      Get.snackbar('Success', 'GHU Found and Matched: $code',
          backgroundColor: Colors.green.withValues(alpha: 0.1),
          snackPosition: SnackPosition.BOTTOM);
      ghuSearchController.clear();
      searchFilter.value = '';
    } else {
      Get.snackbar('Not Found', 'GHU $code not found in eligible items',
          backgroundColor: Colors.orange.withValues(alpha: 0.1),
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  bool get canSubmitBulk {
    if (selectedGhuIds.isEmpty) return false;
    return selectedGhuIds.every((id) => matchedGhus.containsKey(id));
  }

  Future<void> submitBulkScan() async {
    if (!canSubmitBulk) return;

    isLoading.value = true;
    try {
      final itemsToScan = eligibleItems
          .where((item) => selectedGhuIds.contains(item.id))
          .map((item) => {
                "docNumber": item.gcNumber,
                "packageNumber": matchedGhus[item.id],
              })
          .toList();

      final payload = {"scanPurpose": "receipt", "items": itemsToScan};

      final response = await _api.postJson(Endpoints.hubCnInvScan(), payload);
      if (response != null && response['status'] == 'success') {
        Get.snackbar('Success', response['message'] ?? 'Items scanned successfully',
            backgroundColor: Colors.green.withValues(alpha: 0.1));
        
        selectedGhuIds.clear();
        search();
      } else {
        Get.snackbar('Error', response?['message'] ?? 'Failed to scan items',
            backgroundColor: Colors.red.withValues(alpha: 0.1));
      }
    } catch (e) {
      debugPrint("Error submitting bulk scan: $e");
      Get.snackbar('Error', 'An error occurred during scan submission',
          backgroundColor: Colors.red.withValues(alpha: 0.1));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> submitScan(GcDetail item) async {
    final scannedGhu = matchedGhus[item.id];
    if (scannedGhu == null) return;

    isScanning[item.id!] = true;
    try {
      final payload = {
        "scanPurpose": "receipt",
        "items": [
          {
            "docNumber": item.gcNumber,
            "packageNumber": scannedGhu,
          }
        ]
      };

      final response = await _api.postJson(Endpoints.hubCnInvScan(), payload);
      if (response != null && response['status'] == 'success') {
        Get.snackbar('Success', response['message'] ?? 'Item scanned successfully',
            backgroundColor: Colors.green.withValues(alpha: 0.1));
        
        // Refresh the list to move item to Scanned section
        search();
      } else {
        Get.snackbar('Error', response?['message'] ?? 'Failed to scan item',
            backgroundColor: Colors.red.withValues(alpha: 0.1));
      }
    } catch (e) {
      debugPrint("Error submitting scan: $e");
      Get.snackbar('Error', 'An error occurred during scan submission',
          backgroundColor: Colors.red.withValues(alpha: 0.1));
    } finally {
      isScanning[item.id!] = false;
    }
  }

  Future<void> submitDamage({
    required String docNumber,
    required String packageNumber,
    required String type,
    required String severity,
    required String remark,
  }) async {
    isLoading.value = true;
    try {
      final payload = {
        "damagePurpose": "receipt",
        "docNumber": docNumber,
        "damageRemark": remark,
        "damageType": type,
        "damageSeverity": severity,
        "packageNumber": packageNumber
      };

      final response = await _api.postJson(Endpoints.hubCnInvDamage(), payload);
      if (response != null && response['status'] == 'success') {
        Get.back(); // Close dialog
        Get.snackbar('Success', response['message'] ?? 'Damage marked successfully',
            backgroundColor: Colors.green.withValues(alpha: 0.1));
        search(); // Refresh list
      } else {
        Get.snackbar('Error', response?['message'] ?? 'Failed to mark damage',
            backgroundColor: Colors.red.withValues(alpha: 0.1));
      }
    } catch (e) {
      debugPrint("Error marking damage: $e");
      Get.snackbar('Error', 'An error occurred', backgroundColor: Colors.red.withValues(alpha: 0.1));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> submitReceipt() async {
    if (scannedItems.isEmpty) return;

    isLoading.value = true;
    try {
      double totalWt = scannedItems.fold(0, (sum, item) => sum + (item.totalWeight ?? 0));
      double totalVol = scannedItems.fold(0, (sum, item) => sum + (item.totalVolume ?? 0));

      final payload = {
        "tripId": selectedTripId.value,
        "branchId": selectedLocationId.value,
        "vehicleNumber": vehicleNumber.value,
        "driverName": driverName.value,
        "receivingDate": DateTime.now().toIso8601String(),
        "nextLocationIds": [],
        "totalWeight": totalWt,
        "totalVolume": totalVol,
        "details": scannedItems.map((item) => {
          "gcId": item.gcId,
          "docType": "GC",
          "docNumber": item.gcNumber,
          "gcNumber": item.gcNumber,
          "weight": item.totalWeight,
          "volume": item.totalVolume,
          "damaged": item.damage,
          "status": item.damage == true ? "Damage" : "Scanned"
        }).toList()
      };

      final response = await _api.postJson(Endpoints.hubReceiptReceipt(), payload);
      if (response != null && response['status'] == 'success') {
        Get.snackbar('Success', response['message'] ?? 'Receipt submitted successfully',
            backgroundColor: Colors.green.withValues(alpha: 0.1));
        
        // Clear everything and reset
        clearFilters();
        eligibleItems.clear();
        scannedItems.clear();
        matchedGhus.clear();
      } else {
        Get.snackbar('Error', response?['message'] ?? 'Failed to submit receipt',
            backgroundColor: Colors.red.withValues(alpha: 0.1));
      }
    } catch (e) {
      debugPrint("Error submitting receipt: $e");
      Get.snackbar('Error', 'An error occurred during submission',
          backgroundColor: Colors.red.withValues(alpha: 0.1));
    } finally {
      isLoading.value = false;
    }
  }
}
