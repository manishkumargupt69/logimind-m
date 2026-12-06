import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/features/hub/hub_loading/model/hub_loading_models.dart';
import 'package:transportation/features/operations/planning/tripPlanning/models/tripPlanningModels.dart';
import 'package:transportation/routes/app_routes.dart';

class HubLoadingController extends GetxController {
  final ApiService _api = ApiService();
  final RxString storageBranchId = ''.obs;

  // Items Observables
  final RxList<HubLoadingTransaction> eligibleItems = <HubLoadingTransaction>[].obs;
  final RxList<HubLoadingTransaction> scannedItems = <HubLoadingTransaction>[].obs;
  final RxBool isLoading = false.obs;

  // UI state for tabs (0: Eligible Consignments, 1: Scanned Consignments)
  final RxInt selectedTabIndex = 0.obs;

  // Selected checkbox IDs for each tab
  final RxSet<String> selectedEligibleIds = <String>{}.obs;
  final RxSet<String> selectedScannedIds = <String>{}.obs;

  // Search & input controllers
  final TextEditingController packageSearchController = TextEditingController();
  final RxString searchFilter = ''.obs;

  // Top Form Fields Observables
  // 1. Location (Branch)
  final RxString selectedLocationId = ''.obs;
  final RxString selectedLocationName = ''.obs;
  final RxString selectedBranchName = ''.obs;
  final RxMap<String, dynamic> selectedLocationData = <String, dynamic>{}.obs;

  // 2. Bay
  final RxString selectedBayId = ''.obs;
  final RxString selectedBayNumber = ''.obs;
  final RxMap<String, dynamic> selectedBayData = <String, dynamic>{}.obs;

  // 3. Destination (Branch)
  final RxString selectedDestinationId = ''.obs;
  final RxString selectedDestinationName = ''.obs;
  final RxString selectedDestinationBranchName = ''.obs;
  final RxMap<String, dynamic> selectedDestinationData = <String, dynamic>{}.obs;

  // 4. Date & Time
  final Rx<DateTime> selectedDateTime = Rx<DateTime>(DateTime.now());
  final TextEditingController dateTimeController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _initDateTime();
    _loadStorageAndInitialData();
  }

  @override
  void onClose() {
    packageSearchController.dispose();
    dateTimeController.dispose();
    super.onClose();
  }

  void _initDateTime() {
    final now = DateTime.now();
    selectedDateTime.value = now;
    dateTimeController.text = DateFormat('dd-MMM-yyyy hh:mm a').format(now);
  }

  Future<void> pickDateTime(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDateTime.value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (pickedDate != null && context.mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(selectedDateTime.value),
      );

      if (pickedTime != null) {
        final newDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        selectedDateTime.value = newDateTime;
        dateTimeController.text = DateFormat('dd-MMM-yyyy hh:mm a').format(newDateTime);
      }
    }
  }

  Future<void> _loadStorageAndInitialData() async {
    final branchId = await StorageHelper.getSelectedBranchId();
    if (branchId != null && branchId.isNotEmpty) {
      storageBranchId.value = branchId;
    }

    try {
      final payload = {
        "page": 1,
        "limit": 10,
        "filters": storageBranchId.value.isNotEmpty ? {"id": storageBranchId.value} : {},
        "select": {
          "id": true,
          "nameCode": true,
          "branchName": true,
          "branchCode": true,
        }
      };

      final response = await _api.postJson(Endpoints.searchLocation(), payload);
      if (response != null && response['status'] == 'success') {
        final data = response['data']?['data'] as List?;
        if (data != null && data.isNotEmpty) {
          onLocationSelected(data[0]);
          return;
        }
      }
    } catch (e) {
      debugPrint("Error fetching initial location: $e");
    }

    // If branch wasn't auto-resolved, still try to search HubCNInv if branchId exists
    if (storageBranchId.value.isNotEmpty) {
      selectedLocationId.value = storageBranchId.value;
      searchHubCNInv();
    }
  }

  // Payloads
  Map<String, dynamic> getLocationPayload() {
    return {
      "page": 1,
      "limit": 10,
      "filters": storageBranchId.value.isNotEmpty ? {"id": storageBranchId.value} : {},
      "select": {
        "id": true,
        "nameCode": true,
        "branchName": true,
        "branchCode": true,
      }
    };
  }

  Map<String, dynamic> getBayPayload() {
    return {
      "sortOrder": "",
      "sortBy": "",
      "page": 1,
      "limit": 10,
      "select": {
        "id": true,
        "bayNumber": true,
        "branch": {
          "select": {
            "id": true,
            "branchCode": true,
            "branchName": true,
            "bayNumber": true,
          }
        }
      },
      "search": "",
      "filters": {
        "branchId": selectedLocationId.value,
      }
    };
  }

  Map<String, dynamic> getDestinationPayload() {
    return {
      "sortOrder": "asc",
      "sortBy": "nameCode",
      "select": {
        "id": true,
        "nameCode": true,
        "branchName": true,
        "branchCode": true,
      },
      "page": 1,
      "limit": 10
    };
  }

  // Dropdown Selection Handlers
  void onLocationSelected(dynamic data) {
    if (data == null) return;
    final map = data is Map<String, dynamic> ? data : Map<String, dynamic>.from(data);
    selectedLocationData.value = map;
    selectedLocationId.value = map['id']?.toString() ?? '';
    selectedLocationName.value = map['nameCode']?.toString() ?? '';
    selectedBranchName.value = map['branchName']?.toString() ?? '';

    // Reset Bay when location changes
    selectedBayId.value = '';
    selectedBayNumber.value = '';
    selectedBayData.clear();

    // Trigger API call for HubCNInv
    searchHubCNInv();
  }

  void onBaySelected(dynamic data) {
    if (data == null) {
      selectedBayId.value = '';
      selectedBayNumber.value = '';
      selectedBayData.clear();
      return;
    }
    final map = data is Map<String, dynamic> ? data : Map<String, dynamic>.from(data);
    selectedBayData.value = map;
    selectedBayId.value = map['id']?.toString() ?? '';
    selectedBayNumber.value = map['bayNumber']?.toString() ?? '';
  }

  void onDestinationSelected(dynamic data) {
    if (data == null) {
      selectedDestinationId.value = '';
      selectedDestinationName.value = '';
      selectedDestinationBranchName.value = '';
      selectedDestinationData.clear();
      return;
    }
    final map = data is Map<String, dynamic> ? data : Map<String, dynamic>.from(data);
    selectedDestinationData.value = map;
    selectedDestinationId.value = map['id']?.toString() ?? '';
    selectedDestinationName.value = map['nameCode']?.toString() ?? '';
    selectedDestinationBranchName.value = map['branchName']?.toString() ?? '';
  }

  // API Call: search-HubCNInv
  Future<void> searchHubCNInv() async {
    if (selectedLocationId.value.isEmpty) {
      return;
    }

    isLoading.value = true;
    selectedEligibleIds.clear();
    selectedScannedIds.clear();

    try {
      final payload = {
        "filters": {
          "status": "received",
          "branchId": selectedLocationId.value,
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
        final hubData = HubLoadingResponse.fromJson(response['data'] ?? {});

        final allTransactions = <HubLoadingTransaction>[];
        for (HubLoadingItem item in hubData.data ?? <HubLoadingItem>[]) {
          if (item.transactions != null && item.transactions!.isNotEmpty) {
            allTransactions.addAll(item.transactions!);
          }
        }

        eligibleItems.assignAll(allTransactions.where((t) => !t.scan).toList());
        scannedItems.assignAll(allTransactions.where((t) => t.scan).toList());
      } else {
        eligibleItems.clear();
        scannedItems.clear();
      }
    } catch (e) {
      debugPrint("Error loading HubCNInv: $e");
      SnackbarHelper.showError('Failed to load consignment data', title: 'Error');
    } finally {
      isLoading.value = false;
    }
  }

  // Filtered lists
  List<HubLoadingTransaction> get filteredEligibleItems {
    if (searchFilter.value.isEmpty) return eligibleItems;
    final search = searchFilter.value.toLowerCase().trim();
    return eligibleItems.where((t) {
      final pkg = (t.packageNumber ?? '').toLowerCase();
      final doc = (t.docNumber ?? '').toLowerCase();
      final cust = (t.customerName ?? '').toLowerCase();
      final cons = (t.consignorName ?? '').toLowerCase();
      final dest = (t.destinationBranchName ?? t.nextLocationName ?? '').toLowerCase();
      return pkg.contains(search) ||
          doc.contains(search) ||
          cust.contains(search) ||
          cons.contains(search) ||
          dest.contains(search);
    }).toList();
  }

  List<HubLoadingTransaction> get filteredScannedItems {
    if (searchFilter.value.isEmpty) return scannedItems;
    final search = searchFilter.value.toLowerCase().trim();
    return scannedItems.where((t) {
      final pkg = (t.packageNumber ?? '').toLowerCase();
      final doc = (t.docNumber ?? '').toLowerCase();
      final cust = (t.customerName ?? '').toLowerCase();
      final cons = (t.consignorName ?? '').toLowerCase();
      final dest = (t.destinationBranchName ?? t.nextLocationName ?? '').toLowerCase();
      return pkg.contains(search) ||
          doc.contains(search) ||
          cust.contains(search) ||
          cons.contains(search) ||
          dest.contains(search);
    }).toList();
  }

  // Totals
  int get eligibleCount => eligibleItems.length;
  double get eligibleWeight => eligibleItems.fold(0.0, (sum, i) => sum + (i.weight ?? 0.0));
  double get eligibleVolume => eligibleItems.fold(0.0, (sum, i) => sum + (i.volume ?? 0.0));

  int get scannedCount => scannedItems.length;
  double get scannedWeight => scannedItems.fold(0.0, (sum, i) => sum + (i.weight ?? 0.0));
  double get scannedVolume => scannedItems.fold(0.0, (sum, i) => sum + (i.volume ?? 0.0));

  // Selection Checkbox helpers
  void toggleEligibleSelection(String id) {
    if (selectedEligibleIds.contains(id)) {
      selectedEligibleIds.remove(id);
    } else {
      selectedEligibleIds.add(id);
    }
    selectedEligibleIds.refresh();
  }

  void toggleAllEligible(bool? selectAll) {
    if (selectAll == true) {
      selectedEligibleIds.assignAll(filteredEligibleItems.map((e) => e.id));
    } else {
      selectedEligibleIds.clear();
    }
    selectedEligibleIds.refresh();
  }

  void toggleScannedSelection(String id) {
    if (selectedScannedIds.contains(id)) {
      selectedScannedIds.remove(id);
    } else {
      selectedScannedIds.add(id);
    }
    selectedScannedIds.refresh();
  }

  void toggleAllScanned(bool? selectAll) {
    if (selectAll == true) {
      selectedScannedIds.assignAll(filteredScannedItems.map((e) => e.id));
    } else {
      selectedScannedIds.clear();
    }
    selectedScannedIds.refresh();
  }

  // Scanning Method 1: Scan by Barcode / Camera
  Future<bool> scanByBarcode(String barcode) async {
    final code = barcode.trim();
    if (code.isEmpty) return false;

    // Find in eligible items
    final matchIndex = eligibleItems.indexWhere((item) {
      final pkg = (item.packageNumber ?? '').toLowerCase().trim();
      final doc = (item.docNumber ?? '').toLowerCase().trim();
      final target = code.toLowerCase();
      return pkg == target || doc == target;
    });

    if (matchIndex != -1) {
      final item = eligibleItems[matchIndex];
      final itemsToScan = [
        {
          "docNumber": item.docNumber,
          "packageNumber": item.packageNumber,
        }
      ];

      try {
        final payload = {"scanPurpose": "loading", "items": itemsToScan};
        final response = await _api.postJson(Endpoints.hubCnInvScan(), payload);

        if (response != null && response['status'] == 'success') {
          HapticFeedback.vibrate();
          SystemSound.play(SystemSoundType.click);

          SnackbarHelper.showSuccess(
            '${item.docNumber} (${item.packageNumber}) marked as scanned',
            title: 'Success',
          );

          // Refresh list to update scanned state
          await searchHubCNInv();
          return true;
        } else {
          SnackbarHelper.showError(
            response?['message'] ?? 'Failed to mark item as scanned',
            title: 'Error',
          );
          return false;
        }
      } catch (e) {
        debugPrint("Error in scanByBarcode: $e");
        SnackbarHelper.showError(
          'An error occurred while scanning: $e',
          title: 'Error',
        );
        return false;
      }
    } else {
      // Check if already in scannedItems
      final alreadyScanned = scannedItems.any((item) {
        final pkg = (item.packageNumber ?? '').toLowerCase().trim();
        final doc = (item.docNumber ?? '').toLowerCase().trim();
        final target = code.toLowerCase();
        return pkg == target || doc == target;
      });

      if (alreadyScanned) {
        SnackbarHelper.showWarning(
          'Consignment / GHU "$code" is already scanned.',
          title: 'Warning',
        );
      } else {
        SnackbarHelper.showError(
          'No eligible consignment found matching "$code"',
          title: 'Error',
        );
      }
      return false;
    }
  }

  // Scanning Method 2: Scan Selected (Direct Scan of Checked Items)
  Future<void> scanSelectedEligible() async {
    if (selectedEligibleIds.isEmpty) {
      SnackbarHelper.showWarning(
        'Please select at least one consignment to scan',
        title: 'Warning',
      );
      return;
    }

    isLoading.value = true;
    try {
      final itemsToScan = eligibleItems
          .where((item) => selectedEligibleIds.contains(item.id))
          .map((item) => {
                "docNumber": item.docNumber,
                "packageNumber": item.packageNumber,
              })
          .toList();

      final payload = {"scanPurpose": "loading", "items": itemsToScan};
      final response = await _api.postJson(Endpoints.hubCnInvScan(), payload);

      if (response != null && response['status'] == 'success') {
        HapticFeedback.vibrate();
        SystemSound.play(SystemSoundType.click);

        SnackbarHelper.showSuccess('${itemsToScan.length} item(s) scanned successfully', title: 'Success');

        selectedEligibleIds.clear();
        await searchHubCNInv();
      } else {
        SnackbarHelper.showError(response?['message'] ?? 'Failed to scan selected items', title: 'Error');
      }
    } catch (e) {
      debugPrint("Error in scanSelectedEligible: $e");
      SnackbarHelper.showError('An error occurred during scan submission', title: 'Error');
    } finally {
      isLoading.value = false;
    }
  }

  // Direct Scan by Text Input
  void directScanInput() {
    final code = packageSearchController.text.trim();
    if (code.isEmpty) return;
    packageSearchController.clear();
    searchFilter.value = '';
    scanByBarcode(code);
  }

  // Report Damage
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
        SnackbarHelper.showSuccess(response['message'] ?? 'Damage marked successfully', title: 'Success');
        await searchHubCNInv();
      } else {
        SnackbarHelper.showError(response?['message'] ?? 'Failed to mark damage', title: 'Error');
      }
    } catch (e) {
      debugPrint("Error marking damage: $e");
      SnackbarHelper.showError('An error occurred', title: 'Error');
    } finally {
      isLoading.value = false;
    }
  }

  // Action: Load Trip -> Redirect to Trip Planning Form with prefilled fields
  void loadTrip() {
    final itemsToLoad = scannedItems
        .where((item) => selectedScannedIds.contains(item.id))
        .toList();

    if (itemsToLoad.isEmpty) {
      SnackbarHelper.showWarning(
        'Please select at least one scanned consignment to load trip',
        title: 'Warning',
      );
      return;
    }

    final initialJobs = itemsToLoad.map((item) {
      final wt = (item.weight ?? item.parentTotalWeight ?? 0).toDouble();
      final vol = (item.volume ?? item.parentTotalVolume ?? 0).toDouble();
      final src = selectedBranchName.value.isNotEmpty
          ? selectedBranchName.value
          : (item.sourceBranchName ?? '');
      final dest = selectedDestinationBranchName.value.isNotEmpty
          ? selectedDestinationBranchName.value
          : (item.destinationBranchName ?? item.nextLocationName ?? '');

      return TripBookingJob(
        id: item.id,
        jobName: '${item.docNumber ?? ""} (${item.packageNumber ?? ""})',
        gcNumber: item.docNumber,
        bookingNo: item.docNumber,
        cnType: item.docType ?? 'GC',
        totalPackages: item.totalPackages ?? 1,
        totalWeight: wt,
        totalVolume: vol,
        totalDistance: 0.0,
        distance: 0.0,
        from: src,
        to: dest,
        customerName: item.customerName,
        consigneeName: item.consigneeName,
        consignorAddress: item.consignorAddress,
        consigneeAddress: item.consigneeAddress,
        mode: 'Road',
        legBehavior: 'Pickup',
        sequence: 1,
        mandatory: false,
      );
    }).toList();

    // Source name to pass
    final sourceName = selectedBranchName.value.isNotEmpty
        ? selectedBranchName.value
        : (selectedLocationData['branchName']?.toString() ??
            selectedLocationName.value.split('(').first.trim());

    // Destination name to pass
    final destinationName = selectedDestinationBranchName.value.isNotEmpty
        ? selectedDestinationBranchName.value
        : (selectedDestinationData['branchName']?.toString() ??
            (itemsToLoad.first.destinationBranchName ??
                selectedDestinationName.value.split('(').first.trim()));

    // Navigate to Trip Planning Form with prefilled arguments
    Get.toNamed(
      AppRoutes.tripPlanningForm,
      arguments: {
        'isFromAddTrip': true,
        'source': sourceName,
        'sourceData': selectedLocationData.isNotEmpty ? selectedLocationData : {'branchName': sourceName},
        'destination': destinationName,
        'destinationData': selectedDestinationData.isNotEmpty
            ? selectedDestinationData
            : {'branchName': destinationName},
        'startDate': selectedDateTime.value,
        'transportMode': 'Road',
        'legBehaviour': 'Pickup',
        'initialJobs': initialJobs,
      },
    );
  }
}
