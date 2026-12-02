import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../models/de_consolidation_model.dart';
import '../repositories/de_consolidation_repository.dart';

class DeConsolidationController extends GetxController {
  final DeConsolidationRepository? repository;
  final ApiService _api = ApiService();

  DeConsolidationController({this.repository});

  // Storage / User Login Branch
  final RxString storageBranchId = ''.obs;
  final RxString storageBranchName = ''.obs;

  // Dropdown 1: Location (Branch)
  final RxString selectedLocationId = ''.obs;
  final RxString selectedLocationName = ''.obs;
  final RxMap<String, dynamic> selectedLocationData = <String, dynamic>{}.obs;

  // Dropdown 2: FC (Freight Consolidate)
  final RxString selectedFcId = ''.obs;
  final RxString selectedFcNumber = ''.obs;
  final RxMap<String, dynamic> selectedFcData = <String, dynamic>{}.obs;

  // Data Observables
  final RxList<DeConsolidationItem> itemsList = <DeConsolidationItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isScanning = false.obs;
  final RxBool isSubmitting = false.obs;

  // Tab & Search
  final RxInt selectedTabIndex = 0.obs; // 0 = Eligible, 1 = Scanned
  final TextEditingController searchController = TextEditingController();
  final RxString searchFilter = ''.obs;

  // Track selected (to be scanned) and scanned Item IDs
  final RxSet<String> selectedItemIds = <String>{}.obs;
  final RxSet<String> scannedItemIds = <String>{}.obs;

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
      }
      if (branchName != null && branchName.isNotEmpty) {
        storageBranchName.value = branchName;
      }

      Map<String, dynamic>? matchedLocation;

      // 1. Try matching by stored branch/location ID
      if (branchId != null && branchId.isNotEmpty) {
        final response = await _api.postJson(
          Endpoints.searchLocation(),
          {
            "filters": {"id": branchId},
            "select": {"nameCode": true, "id": true},
            "page": 1,
            "limit": 10,
          },
        );

        if (response != null && response['status'] == 'success') {
          final dataList = response['data']?['data'] as List?;
          if (dataList != null && dataList.isNotEmpty) {
            final match = dataList.firstWhere(
              (element) => element['id']?.toString() == branchId,
              orElse: () => dataList[0],
            );
            matchedLocation = Map<String, dynamic>.from(match);
          }
        }
      }

      // 2. Fallback: match by stored branchName if ID was not a location ID
      if (matchedLocation == null && branchName != null && branchName.trim().isNotEmpty) {
        final cleanBranchName = branchName.trim();
        final response = await _api.postJson(
          Endpoints.searchLocation(),
          {
            "filters": {
              "nameCode": {"contains": cleanBranchName}
            },
            "sortBy": "nameCode",
            "sortOrder": "asc",
            "select": {"nameCode": true, "id": true},
            "page": 1,
            "limit": 10,
          },
        );

        if (response != null && response['status'] == 'success') {
          final dataList = response['data']?['data'] as List?;
          if (dataList != null && dataList.isNotEmpty) {
            matchedLocation = Map<String, dynamic>.from(dataList[0]);
          }
        }
      }

      // 3. Apply matched location if found
      if (matchedLocation != null) {
        onLocationSelected(matchedLocation);
      }
    } catch (e) {
      debugPrint("Error loading initial branch: $e");
    }
  }

  Map<String, dynamic> getLocationPayload() {
    return {
      "sortOrder": "asc",
      "sortBy": "nameCode",
      "select": {"nameCode": true, "id": true},
    };
  }

  Map<String, dynamic> getFcPayload() {
    return {
      "branchId": selectedLocationId.value,
      "select": {
        "id": true,
        "fcNumber": true,
        "branchId": true,
        "scan": true,
        "destnation": true,
        "outputGHUType": true,
        "outputGHUNumber": true,
        "fcDate": true,
        "totalWeight": true,
        "totalVolume": true,
        "originalPackageCount": true,
        "deconsolidatedPackageCount": true,
        "remainingPackageCount": true,
        "deconsolidationStatus": true,
      }
    };
  }

  void onLocationSelected(dynamic data) {
    if (data == null) {
      selectedLocationData.clear();
      selectedLocationId.value = '';
      selectedLocationName.value = '';
      selectedFcId.value = '';
      selectedFcNumber.value = '';
      selectedFcData.clear();
      itemsList.clear();
      selectedItemIds.clear();
      scannedItemIds.clear();
      return;
    }
    final map = Map<String, dynamic>.from(data);
    selectedLocationData.value = map;
    selectedLocationId.value = map['id']?.toString() ?? '';
    selectedLocationName.value = map['nameCode']?.toString() ?? '';

    // Clear FC and items when location changes
    selectedFcId.value = '';
    selectedFcNumber.value = '';
    selectedFcData.clear();
    itemsList.clear();
    selectedItemIds.clear();
    scannedItemIds.clear();
  }

  void onFcSelected(dynamic data) {
    if (data == null) {
      selectedFcData.clear();
      selectedFcId.value = '';
      selectedFcNumber.value = '';
      itemsList.clear();
      selectedItemIds.clear();
      scannedItemIds.clear();
      return;
    }
    final map = Map<String, dynamic>.from(data);
    selectedFcData.value = map;
    selectedFcId.value = map['id']?.toString() ?? '';
    selectedFcNumber.value = map['fcNumber']?.toString() ?? '';

    // Automatically fetch FC details when FC is selected
    fetchFcItems();
  }

  void resetData() {
    selectedFcId.value = '';
    selectedFcNumber.value = '';
    selectedFcData.clear();
    itemsList.clear();
    selectedItemIds.clear();
    scannedItemIds.clear();
    searchController.clear();
    searchFilter.value = '';
    selectedTabIndex.value = 0;
  }

  Future<void> fetchFcItems({bool showWarningIfEmpty = true}) async {
    if (selectedLocationId.value.isEmpty) {
      if (showWarningIfEmpty) {
        SnackbarHelper.showWarning('Please select Location (Branch)');
      }
      return;
    }

    if (selectedFcId.value.isEmpty) {
      if (showWarningIfEmpty) {
        SnackbarHelper.showWarning('Please select Freight Consolidate (FC)');
      }
      return;
    }

    try {
      isLoading.value = true;

      final response = await _api.postJson(
        Endpoints.detailsFc(selectedFcId.value),
        {},
      );

      if (response != null && response['status'] == 'success') {
        final dataObj = response['data'];
        Map<String, dynamic>? fcMap;

        if (dataObj is Map) {
          fcMap = Map<String, dynamic>.from(dataObj);
          if (fcMap['data'] is Map) {
            fcMap = Map<String, dynamic>.from(fcMap['data']);
          }
        }

        final parentFcId = fcMap?['id']?.toString() ?? selectedFcId.value;
        final parentFcNum = fcMap?['fcNumber']?.toString() ?? selectedFcNumber.value;
        if (parentFcNum.isNotEmpty && selectedFcNumber.value.isEmpty) {
          selectedFcNumber.value = parentFcNum;
        }

        final List<DeConsolidationItem> mapped = [];

        if (fcMap != null && fcMap['gcs'] is List) {
          final gcsList = fcMap['gcs'] as List;
          for (final gcRaw in gcsList) {
            if (gcRaw is! Map) continue;
            final gc = Map<String, dynamic>.from(gcRaw);
            final cnNum = gc['gcNumber']?.toString() ?? gc['docNumber']?.toString() ?? '';
            final nextLocName = gc['nextLocationName']?.toString() ?? '';
            final nextLocCode = gc['nextLocationCode']?.toString() ?? '';
            final rawDetails = gc['details'] as List?;

            if (rawDetails != null) {
              for (final detailRaw in rawDetails) {
                if (detailRaw is! Map) continue;
                final detail = Map<String, dynamic>.from(detailRaw);
                final labelSerials = detail['labelSerials'] as List?;

                if (labelSerials != null && labelSerials.isNotEmpty) {
                  for (final serialRaw in labelSerials) {
                    if (serialRaw is Map) {
                      final serialMap = Map<String, dynamic>.from(serialRaw);
                      final pkgNo = (serialMap['packageNumber'] ??
                              serialMap['serialNo'] ??
                              detail['ghuCode'] ??
                              '')
                          .toString();
                      final itemJson = <String, dynamic>{
                        ...detail,
                        ...serialMap,
                        'id': serialMap['id']?.toString() ?? '${detail['id']}_$pkgNo',
                        'cnNumber': cnNum,
                        'ghuNumber': pkgNo,
                        'ghuName': detail['ghuName']?.toString() ?? '',
                        'quantity': detail['quantity'],
                        'weight': detail['totalWeight'] ?? detail['weight'],
                        'volume': detail['totalVolume'] ?? detail['volume'],
                        'destination': nextLocName,
                        'destinationCode': nextLocCode,
                        'scan': serialMap['scan'] == true,
                        'damage': serialMap['damage'] == true || detail['damage'] == true,
                      };
                      mapped.add(
                        DeConsolidationItem.fromJson(
                          itemJson,
                          parentFcId: parentFcId,
                          parentFcNumber: parentFcNum,
                        ),
                      );
                    } else {
                      final pkgNo = serialRaw.toString().trim();
                      if (pkgNo.isEmpty) continue;
                      final itemJson = <String, dynamic>{
                        ...detail,
                        'id': '${detail['id']}_$pkgNo',
                        'cnNumber': cnNum,
                        'ghuNumber': pkgNo,
                        'ghuName': detail['ghuName']?.toString() ?? '',
                        'quantity': detail['quantity'],
                        'weight': detail['totalWeight'] ?? detail['weight'],
                        'volume': detail['totalVolume'] ?? detail['volume'],
                        'destination': nextLocName,
                        'destinationCode': nextLocCode,
                      };
                      mapped.add(
                        DeConsolidationItem.fromJson(
                          itemJson,
                          parentFcId: parentFcId,
                          parentFcNumber: parentFcNum,
                        ),
                      );
                    }
                  }
                } else {
                  final itemJson = <String, dynamic>{
                    ...detail,
                    'cnNumber': cnNum,
                    'ghuNumber': detail['ghuSrNo'] ?? detail['ghuCode'] ?? '',
                    'destination': nextLocName,
                    'destinationCode': nextLocCode,
                  };
                  mapped.add(
                    DeConsolidationItem.fromJson(
                      itemJson,
                      parentFcId: parentFcId,
                      parentFcNumber: parentFcNum,
                    ),
                  );
                }
              }
            }
          }
        } else if (fcMap != null && fcMap['details'] is List) {
          final detailsList = fcMap['details'] as List;
          for (final e in detailsList.whereType<Map>()) {
            mapped.add(
              DeConsolidationItem.fromJson(
                Map<String, dynamic>.from(e),
                parentFcId: parentFcId,
                parentFcNumber: parentFcNum,
              ),
            );
          }
        }

        itemsList.assignAll(mapped);
        scannedItemIds.clear();
        for (final item in mapped) {
          if (item.scan) {
            scannedItemIds.add(item.id);
            selectedItemIds.remove(item.id);
          }
        }
      } else {
        if (showWarningIfEmpty) {
          SnackbarHelper.showWarning(response?['message'] ?? 'No FC details found');
        }
        itemsList.clear();
      }
    } catch (e) {
      debugPrint("Error fetching FC details: $e");
      if (showWarningIfEmpty) {
        SnackbarHelper.showError('Failed to fetch FC details: ${e.toString()}');
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Toggles card selection for scanning (does NOT scan immediately)
  void toggleItemSelection(DeConsolidationItem item) {
    if (item.scan) return;
    if (selectedItemIds.contains(item.id)) {
      selectedItemIds.remove(item.id);
    } else {
      selectedItemIds.add(item.id);
    }
  }

  void undoScanItem(DeConsolidationItem item) {
    item.scan = false;
    scannedItemIds.remove(item.id);
    selectedItemIds.remove(item.id);
    itemsList.refresh();
  }

  /// Selects or deselects all currently filtered eligible items
  void toggleSelectAllEligible() {
    final eligible = filteredItems.where((i) => !i.scan).toList();
    if (eligible.isEmpty) return;

    final allSelected = eligible.every((i) => selectedItemIds.contains(i.id));
    if (allSelected) {
      for (final item in eligible) {
        selectedItemIds.remove(item.id);
      }
    } else {
      for (final item in eligible) {
        selectedItemIds.add(item.id);
      }
    }
  }

  Future<bool> scanItems(List<DeConsolidationItem> targetItems) async {
    if (targetItems.isEmpty || isScanning.value) return false;

    try {
      isScanning.value = true;

      final scanPayload = {
        "scanPurpose": "deconsolidation",
        "items": targetItems
            .map((item) => {
                  "docNumber": item.cnNumber.isNotEmpty ? item.cnNumber : item.fcNumber,
                  "packageNumber": item.ghuNumber,
                })
            .toList(),
      };

      final scanResponse = await _api.postJson(
        Endpoints.hubCnInvScan(),
        scanPayload,
      );

      if (scanResponse != null && scanResponse['status'] == 'success') {
        SnackbarHelper.showSuccess(
          scanResponse['message'] ?? 'Scan completed successfully.',
        );

        for (final item in targetItems) {
          selectedItemIds.remove(item.id);
        }

        // Refresh via details-fc/<fcId>; items with "scan": true move to Scanned tab
        await fetchFcItems(showWarningIfEmpty: false);
        return true;
      } else {
        SnackbarHelper.showError(
          scanResponse?['message'] ?? 'Failed to scan selected item(s)',
        );
        return false;
      }
    } catch (e) {
      debugPrint("Error scanning items for deconsolidation: $e");
      SnackbarHelper.showError('Scan failed: ${e.toString()}');
      return false;
    } finally {
      isScanning.value = false;
    }
  }

  /// Hits /api/hubCNInv/scan with scanPurpose: "deconsolidation" and then refreshes via /api/hubFreightConsolidate/details-fc/<fcId>
  Future<void> scanSelectedItems() async {
    final selectedEligible = itemsList
        .where((i) => !i.scan && selectedItemIds.contains(i.id))
        .toList();

    if (selectedEligible.isEmpty) {
      SnackbarHelper.showWarning('Please select at least one GHU to scan');
      return;
    }

    await scanItems(selectedEligible);
  }

  Future<bool> scanByBarcode(String code) async {
    final cleanCode = code.trim().toLowerCase();
    if (cleanCode.isEmpty) return false;

    final matched = itemsList.where((item) {
      if (item.scan) return false;
      return item.ghuNumber.toLowerCase() == cleanCode ||
          item.cnNumber.toLowerCase() == cleanCode ||
          item.id.toLowerCase() == cleanCode;
    }).toList();

    if (matched.isNotEmpty) {
      return await scanItems(matched);
    } else {
      SnackbarHelper.showWarning('No matching eligible GHU found for "$code"');
      return false;
    }
  }

  List<DeConsolidationItem> get filteredItems {
    final query = searchFilter.value.trim().toLowerCase();

    return itemsList.where((item) {
      final matchesSearch = query.isEmpty ||
          item.cnNumber.toLowerCase().contains(query) ||
          item.ghuNumber.toLowerCase().contains(query) ||
          item.ghuName.toLowerCase().contains(query) ||
          item.fcNumber.toLowerCase().contains(query) ||
          item.id.toLowerCase().contains(query) ||
          (item.destination != null && item.destination!.toLowerCase().contains(query));

      if (!matchesSearch) return false;

      if (selectedTabIndex.value == 0) {
        // Tab 0: Eligible (scan == false)
        return !item.scan;
      } else {
        // Tab 1: Scanned (scan == true)
        return item.scan;
      }
    }).toList();
  }

  int get totalItemsCount => itemsList.length;
  int get scannedItemsCount => itemsList.where((i) => i.scan).length;
  int get eligibleItemsCount => itemsList.where((i) => !i.scan).length;
  int get selectedEligibleCount =>
      itemsList.where((i) => !i.scan && selectedItemIds.contains(i.id)).length;

  int get totalCnsCount => itemsList
      .map((i) => i.cnNumber)
      .where((cn) => cn.isNotEmpty)
      .toSet()
      .length;

  num get totalWeight => itemsList.fold(0, (sum, i) => sum + (i.weight ?? 0));
  num get totalVolume => itemsList.fold(0, (sum, i) => sum + (i.volume ?? 0));

  Future<void> submitDeConsolidation() async {
    if (scannedItemsCount == 0) {
      SnackbarHelper.showWarning('Please scan at least one item to deconsolidate');
      return;
    }

    final fcNumber = selectedFcNumber.value.isNotEmpty
        ? selectedFcNumber.value
        : (itemsList.isNotEmpty ? itemsList.first.fcNumber : '');

    if (selectedLocationId.value.isEmpty || fcNumber.isEmpty) {
      SnackbarHelper.showWarning('Please select Location and FC Number');
      return;
    }

    try {
      isSubmitting.value = true;

      final payload = {
        "branchId": selectedLocationId.value,
        "fcNumber": fcNumber,
      };

      final response = await _api.postJson(
        Endpoints.hubFreightDeconsolidate(),
        payload,
      );

      if (response != null && (response['status'] == 'success' || response['status'] == 200)) {
        SnackbarHelper.showSuccess(
          response['message'] ?? 'Hub freight deconsolidation completed successfully.',
        );
        resetData();
      } else {
        SnackbarHelper.showError(response?['message'] ?? 'Failed to complete deconsolidation');
      }
    } catch (e) {
      debugPrint("Error submitting deconsolidation: $e");
      SnackbarHelper.showError('Submission failed: ${e.toString()}');
    } finally {
      isSubmitting.value = false;
    }
  }
}
