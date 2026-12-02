import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/features/hub/hub_loading/model/hub_loading_models.dart';

class HubLoadingController extends GetxController {
  final ApiService _api = ApiService();
  final RxString storageBranchId = ''.obs;

  // Observables for items
  final RxList<HubLoadingTransaction> scannedItems = <HubLoadingTransaction>[].obs;
  final RxList<HubLoadingTransaction> eligibleItems = <HubLoadingTransaction>[].obs;
  final RxBool isLoading = false.obs;

  // UI state for tabs
  final RxInt selectedTabIndex = 0.obs;

  // Track matched items after scanning
  final RxSet<String> selectedTransactionIds = <String>{}.obs;
  final RxMap<String, String> matchedPackages = <String, String>{}.obs;

  // Search
  final TextEditingController packageSearchController = TextEditingController();
  final RxString searchFilter = ''.obs;

  // Observables for fields
  final RxString selectedLocationId = ''.obs;
  final RxString selectedLocationName = ''.obs;
  final RxString selectedBranchName = ''.obs;
  
  final RxString selectedTripId = ''.obs;
  final RxString vehicleNumber = ''.obs;
  final RxString driverName = ''.obs;
  final RxString vehicleCapacity = ''.obs;
  
  final RxInt totalWeight = 0.obs;
  final RxInt totalVolume = 0.obs;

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
        final payload = {
          "filters": {"id": branchId},
          "select": {"id": true, "nameCode": true, "branchName": true}
        };
        final response = await _api.postJson(Endpoints.searchLocation(), payload);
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
      "select": {"id": true, "nameCode": true, "branchName": true}
    };
  }

  Map<String, dynamic> getTripPayload() {
    String searchName = selectedBranchName.value;
    return {
      "filters": {
        "OR": [
          {
            "source": {
              "contains": searchName
            }
          },
          {
            "via": {
              "contains": searchName
            }
          }
        ]
      },
      "select": {
        "id": true,
        "tripNumber": true,
        "vehicleNumber": true,
        "driverName": true,
        "vehicleType": {
          "select": {
            "capacity": true
          }
        }
      }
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
    vehicleCapacity.value = '';
  }

  void onTripSelected(dynamic data) {
    selectedTripData.value = Map<String, dynamic>.from(data);
    selectedTripId.value = data['id'] ?? '';
    vehicleNumber.value = data['vehicleNumber'] ?? 'N/A';
    driverName.value = data['driverName'] ?? 'N/A';

    // Extract capacity from nested vehicleType
    final vType = data['vehicleType'] as Map?;
    vehicleCapacity.value = vType?['capacity']?.toString() ?? 'N/A';
    
    // Automatically trigger search when trip is selected
    search();
  }

  void clearFilters() {
    selectedTripId.value = '';
    selectedTripData.clear();
    vehicleNumber.value = '';
    driverName.value = '';
    vehicleCapacity.value = '';
    
    eligibleItems.clear();
    scannedItems.clear();
    matchedPackages.clear();
    selectedTransactionIds.clear();
    
    _initDateTime();
  }

  void search() async {
    if (selectedLocationId.value.isEmpty) {
      Get.snackbar('Error', 'Please select a Location',
          backgroundColor: Colors.red.withValues(alpha: 0.1));
      return;
    }

    isLoading.value = true;
    matchedPackages.clear();
    selectedTransactionIds.clear();
    searchFilter.value = '';
    packageSearchController.clear();
    totalWeight.value = 0;
    totalVolume.value = 0;

    try {
      final payload = {
        "filters": {
          "status":"received",
          "gc": {
            "bookingJobs": {
              "some": {
                "tripId": selectedTripId.value
              }
            }
          }
        },
        "select": {
          "id": true,
          "docNumber": true,
          "fcNumber": true,
          "ghuName": true,
          "docType": true,
          "scan": true,
          "damage": true,
          "damageRemarks": true,
          "customerName": true,
          "consignorName": true,
          "consigneeName": true,
          "consignorAddress": true,
          "consigneeAddress": true,
          "sourceBranchName": true,
          "totalPackages": true,
          "totalVolume": true,
          "totalWeight": true,
          "destinationBranchName": true,
          "transactions": {
            "select": {
              "id": true,
              "packageNumber": true,
              "weight": true,
              "volume": true,
              "scan": true,
              "activityType": true,
              "remarks": true,
              "damage": true,
              "damageRemarks": true,
              "bayNumberId": true
            }
          },
          "branch": {
            "select": {
              "nameCode": true
            }
          },
          "nextLocation": {
            "select": {
              "nameCode": true
            }
          }
        }
      };

      final response = await _api.postJson(Endpoints.searchHubCnInv(), payload);


      if (response != null && response['status'] == 'success') {
        final hubData = HubLoadingResponse.fromJson(response['data']);

        final allTransactions = <HubLoadingTransaction>[];
        for (HubLoadingItem item in hubData.data ?? <HubLoadingItem>[]) {
          if (item.transactions != null) {
            allTransactions.addAll(item.transactions!);
          }
        }

        eligibleItems.assignAll(allTransactions.where((t) => t.scan != true).toList());
        scannedItems.assignAll(allTransactions.where((t) => t.scan == true).toList());
      } else {
        eligibleItems.clear();
        scannedItems.clear();
      }
    } catch (e) {
      debugPrint("Error searching Items: $e");
      Get.snackbar('Error', 'Failed to load items', backgroundColor: Colors.red.withValues(alpha: 0.1));
    } finally {
      isLoading.value = false;
    }
  }

  List<HubLoadingTransaction> get filteredEligibleItems {
    if (searchFilter.value.isEmpty) return eligibleItems;
    final search = searchFilter.value.toLowerCase();
    return eligibleItems.where((t) {
      final pkg = (t.packageNumber ?? '').toLowerCase();
      final doc = (t.docNumber ?? '').toLowerCase();
      return pkg.contains(search) || doc.contains(search);
    }).toList();
  }

  void toggleSelection(String id) {
    if (selectedTransactionIds.contains(id)) {
      selectedTransactionIds.remove(id);
    } else {
      selectedTransactionIds.add(id);
    }
  }

  bool get canSubmitBulk {
    if (selectedTransactionIds.isEmpty) return false;
    return selectedTransactionIds.every((id) => matchedPackages.containsKey(id));
  }

  Future<void> submitBulkScan() async {
    if (!canSubmitBulk) return;

    isLoading.value = true;
    try {
      final itemsToScan = eligibleItems
          .where((item) => selectedTransactionIds.contains(item.id))
          .map((item) => {
                "docNumber": item.docNumber,
                "packageNumber": matchedPackages[item.id],
              })
          .toList();

      final payload = {"scanPurpose": "loading", "items": itemsToScan};

      final response = await _api.postJson(Endpoints.hubCnInvScan(), payload);
      if (response != null && response['status'] == 'success') {
        Get.snackbar('Success', response['message'] ?? 'Items scanned successfully',
            backgroundColor: Colors.green.withValues(alpha: 0.1));
        
        selectedTransactionIds.clear();
        search();
      } else {
        Get.snackbar('Error', response?['message'] ?? 'Failed to scan items',
            backgroundColor: Colors.red.withValues(alpha: 0.1));
      }
    } catch (e) {
      debugPrint("Error submitting scan: $e");
      Get.snackbar('Error', 'An error occurred during scan submission',
          backgroundColor: Colors.red.withValues(alpha: 0.1));
    } finally {
      isLoading.value = false;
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
        "damagePurpose": "loading",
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
        search();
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

  bool get hasSelectedScannedItems => scannedItems.any((item) => selectedTransactionIds.contains(item.id));

  Future<void> submitLoading() async {
    final itemsToLoad = scannedItems.where((item) => selectedTransactionIds.contains(item.id)).toList();

    if (itemsToLoad.isEmpty) {
       Get.snackbar('Alert', 'Please select at least one scanned item to Load Trip', 
          backgroundColor: Colors.orange.withValues(alpha: 0.1));
       return;
    }

    if (selectedTripId.value.isEmpty) {
       Get.snackbar('Error', 'Please select a Trip', backgroundColor: Colors.red.withValues(alpha: 0.1));
       return;
    }

    isLoading.value = true;
    try {
      double totalWt = itemsToLoad.fold(0, (sum, item) => sum + (item.weight ?? 0));
      double totalVol = itemsToLoad.fold(0, (sum, item) => sum + (item.volume ?? 0));

      final payload = {
        "tripId": selectedTripId.value,
        "branchId": selectedLocationId.value,
        "vehicleNumber": vehicleNumber.value,
        "driverName": driverName.value,
        "loadingDate": DateTime.now().toIso8601String(),
        "totalWeight": totalWt,
        "totalVolume": totalVol,
        "details": itemsToLoad.map((item) => {
          "gcId": item.hubCnInvId,
          "docType": "GHU",
          "docNumber": item.docNumber,
          "weight": item.weight,
          "volume": item.volume,
          "destination": item.nextLocationName,
          "damaged": item.damage,
        }).toList()
      };


      final response = await _api.postJson(Endpoints.hubLoadingLoading(), payload);
      if (response != null && response['status'] == 'success') {
        Get.snackbar('Success', response['message'] ?? 'Loading submitted successfully',
            backgroundColor: Colors.green.withValues(alpha: 0.1));
        
        clearFilters();
      } else {
        Get.snackbar('Error', response?['message'] ?? 'Failed to submit loading',
            backgroundColor: Colors.red.withValues(alpha: 0.1));
      }
    } catch (e) {
      debugPrint("Error submitting loading: $e");
      Get.snackbar('Error', 'An error occurred during submission',
          backgroundColor: Colors.red.withValues(alpha: 0.1));
    } finally {
      isLoading.value = false;
    }
  }
}
