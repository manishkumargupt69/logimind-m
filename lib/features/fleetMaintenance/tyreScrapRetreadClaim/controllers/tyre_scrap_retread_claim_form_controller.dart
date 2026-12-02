import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'tyre_scrap_retread_claim_controller.dart';

class TyreScrapRetreadClaimFormController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  // ─── BASIC INFO STATES ──────────────────────────────────────────
  final RxString orderType = 'Claim'.obs; // 'Claim', 'Remould', 'Scrap'

  final RxString selectedLocationId = ''.obs;
  final RxString selectedLocationName = ''.obs;

  final RxString selectedStoreId = ''.obs;
  final RxString selectedStoreName = ''.obs;

  final RxString selectedVendorId = ''.obs;
  final RxString selectedVendorName = ''.obs;

  final TextEditingController totalTyresController = TextEditingController(text: '2');
  final Rx<DateTime> orderDate = Rx<DateTime>(DateTime.now());
  final TextEditingController remarksController = TextEditingController();

  // ─── EDIT MODE ──────────────────────────────────────────────────
  final RxBool isEditMode = false.obs;
  final RxString editOrderId = ''.obs;

  // Version counters to force rebuild of dropdowns when cascade resets
  final RxInt locationDropdownVersion = 0.obs;
  final RxInt storeDropdownVersion = 0.obs;
  final RxInt vendorDropdownVersion = 0.obs;
  final RxInt tyreDropdownVersion = 0.obs;

  // ─── TYRES LIST ────────────────────────────────────────────────
  final RxList<Map<String, dynamic>> addedTyres = <Map<String, dynamic>>[].obs;

  // ─── POPUP FORM STATES (DRIVER COMPLAINTS STYLE) ───────────────
  final RxString popupSelectedTyreId = ''.obs;
  final Rxn<Map<String, dynamic>> popupSelectedTyreOption = Rxn<Map<String, dynamic>>();
  final TextEditingController popupSaleAmountController = TextEditingController();
  final TextEditingController popupTyreRemarksController = TextEditingController();

  // ─── LOADING / SUBMITTING ──────────────────────────────────────
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isSavingDraft = false.obs;

  // ─── COMPUTED GETTERS ──────────────────────────────────────────
  int get totalTyres {
    final text = totalTyresController.text.trim();
    if (text.isEmpty) return 0;
    return int.tryParse(text) ?? 0;
  }

  int get balanceQty {
    final diff = totalTyres - addedTyres.length;
    return diff < 0 ? 0 : diff;
  }

  String get inventoryStatusCode {
    final lower = orderType.value.toLowerCase();
    if (lower == 'claim') return 'WCM';
    if (lower == 'remould' || lower == 'retread') return 'RMM';
    if (lower == 'scrap') return 'SCM';
    return '';
  }

  bool get isScrap => orderType.value.toLowerCase() == 'scrap';

  @override
  void onInit() {
    super.onInit();
    totalTyresController.addListener(() {
      update();
    });

    String? orderId;
    if (Get.arguments != null) {
      if (Get.arguments is Map) {
        orderId = Get.arguments['orderId']?.toString() ?? Get.arguments['id']?.toString();
      } else if (Get.arguments is String) {
        orderId = Get.arguments.toString();
      }
    }

    if (orderId != null && orderId.isNotEmpty) {
      isEditMode.value = true;
      editOrderId.value = orderId;
      loadOrderDetails(orderId);
    }
  }

  @override
  void onClose() {
    totalTyresController.dispose();
    remarksController.dispose();
    popupSaleAmountController.dispose();
    popupTyreRemarksController.dispose();
    super.onClose();
  }

  // ─── CASCADE HANDLERS ──────────────────────────────────────────
  void onOrderTypeChanged(String type) {
    if (orderType.value == type) return;
    orderType.value = type;
    // Clear added tyres since inventoryStatus filter changes
    if (addedTyres.isNotEmpty) {
      addedTyres.clear();
    }
    clearPopupForm();
    tyreDropdownVersion.value++;
  }

  void onLocationSelected(Map<String, dynamic>? opt) {
    final id = opt?['id']?.toString() ?? '';
    final name = opt?['nameCode']?.toString() ?? opt?['name']?.toString() ?? '';

    if (selectedLocationId.value != id) {
      selectedLocationId.value = id;
      selectedLocationName.value = name;

      // Reset downstream store selection
      selectedStoreId.value = '';
      selectedStoreName.value = '';
      storeDropdownVersion.value++;

      addedTyres.clear();
      clearPopupForm();
      tyreDropdownVersion.value++;
    }
  }

  void onStoreSelected(Map<String, dynamic>? opt) {
    final id = opt?['id']?.toString() ?? '';
    final name = opt?['storeName']?.toString() ?? '';

    if (selectedStoreId.value != id) {
      selectedStoreId.value = id;
      selectedStoreName.value = name;

      addedTyres.clear();
      clearPopupForm();
      tyreDropdownVersion.value++;
    }
  }

  void onVendorSelected(Map<String, dynamic>? opt) {
    final id = opt?['id']?.toString() ?? '';
    final name = opt?['nameCode']?.toString() ?? opt?['name']?.toString() ?? '';

    if (selectedVendorId.value != id) {
      selectedVendorId.value = id;
      selectedVendorName.value = name;

      addedTyres.clear();
      clearPopupForm();
      tyreDropdownVersion.value++;
    }
  }

  // ─── POPUP METHODS ─────────────────────────────────────────────
  void clearPopupForm() {
    popupSelectedTyreId.value = '';
    popupSelectedTyreOption.value = null;
    popupSaleAmountController.clear();
    popupTyreRemarksController.clear();
    tyreDropdownVersion.value++;
  }

  void onPopupTyreSelected(Map<String, dynamic>? opt) {
    if (opt == null) {
      popupSelectedTyreId.value = '';
      popupSelectedTyreOption.value = null;
      return;
    }
    popupSelectedTyreId.value = opt['id']?.toString() ?? '';
    popupSelectedTyreOption.value = Map<String, dynamic>.from(opt);
  }

  bool addTyreFromPopup() {
    if (popupSelectedTyreId.value.isEmpty || popupSelectedTyreOption.value == null) {
      showCommonDialog(
        title: 'Required Field',
        message: 'Please select a tyre first.',
        isError: true,
      );
      return false;
    }

    if (addedTyres.length >= totalTyres) {
      showCommonDialog(
        title: 'Limit Reached',
        message: 'You have already added the maximum number of tyres ($totalTyres). Increase Total Tyres if needed.',
        isError: true,
      );
      return false;
    }

    // Check if already added
    final tyreId = popupSelectedTyreId.value;
    final isDuplicate = addedTyres.any((t) => t['id']?.toString() == tyreId);
    if (isDuplicate) {
      showCommonDialog(
        title: 'Duplicate Tyre',
        message: 'This tyre is already added to the order.',
        isError: true,
      );
      return false;
    }

    final tyreData = Map<String, dynamic>.from(popupSelectedTyreOption.value!);
    final saleAmountText = popupSaleAmountController.text.trim();
    tyreData['saleAmount'] = (isScrap && saleAmountText.isNotEmpty)
        ? (num.tryParse(saleAmountText) ?? saleAmountText)
        : null;
    tyreData['remarks'] = popupTyreRemarksController.text.trim();

    addedTyres.add(tyreData);
    clearPopupForm();
    return true;
  }

  void startEditingTyre(int index) {
    if (index < 0 || index >= addedTyres.length) return;
    final item = addedTyres[index];
    popupSelectedTyreId.value = item['id']?.toString() ?? '';
    popupSelectedTyreOption.value = Map<String, dynamic>.from(item);
    popupSaleAmountController.text =
        (isScrap && item['saleAmount'] != null) ? item['saleAmount'].toString() : '';
    popupTyreRemarksController.text =
        item['remarks'] != null ? item['remarks'].toString() : '';
  }

  bool updateTyreFromPopup(int index, {bool clearForm = true}) {
    if (index < 0 || index >= addedTyres.length) return false;

    if (popupSelectedTyreId.value.isEmpty || popupSelectedTyreOption.value == null) {
      showCommonDialog(
        title: 'Required Field',
        message: 'Please select a tyre first.',
        isError: true,
      );
      return false;
    }

    final tyreId = popupSelectedTyreId.value;
    final isDuplicate = addedTyres.asMap().entries.any(
          (entry) => entry.key != index && entry.value['id']?.toString() == tyreId,
        );
    if (isDuplicate) {
      showCommonDialog(
        title: 'Duplicate Tyre',
        message: 'This tyre is already added to the order.',
        isError: true,
      );
      return false;
    }

    final tyreData = Map<String, dynamic>.from(popupSelectedTyreOption.value!);
    final saleAmountText = popupSaleAmountController.text.trim();
    tyreData['saleAmount'] = (isScrap && saleAmountText.isNotEmpty)
        ? (num.tryParse(saleAmountText) ?? saleAmountText)
        : null;
    tyreData['remarks'] = popupTyreRemarksController.text.trim();

    final oldItem = addedTyres[index];
    if (oldItem['orderTyreItemId'] != null &&
        (tyreData['id'] == oldItem['id'] || tyreData['id'] == oldItem['tyreId'])) {
      tyreData['orderTyreItemId'] = oldItem['orderTyreItemId'];
    }

    addedTyres[index] = tyreData;
    if (clearForm) {
      clearPopupForm();
    }
    return true;
  }

  void removeTyre(int index) {
    if (index >= 0 && index < addedTyres.length) {
      addedTyres.removeAt(index);
    }
  }

  // ─── VALIDATION ─────────────────────────────────────────────────
  bool validateForm({required bool isSubmit}) {
    if (selectedLocationId.value.isEmpty) {
      showCommonDialog(
        title: 'Required Field',
        message: 'Please select a Location.',
        isError: true,
      );
      return false;
    }

    if (selectedStoreId.value.isEmpty) {
      showCommonDialog(
        title: 'Required Field',
        message: 'Please select a Store.',
        isError: true,
      );
      return false;
    }

    if (selectedVendorId.value.isEmpty) {
      showCommonDialog(
        title: 'Required Field',
        message: 'Please select a Vendor.',
        isError: true,
      );
      return false;
    }

    if (totalTyres <= 0) {
      showCommonDialog(
        title: 'Invalid Field',
        message: 'Total Tyres must be greater than 0.',
        isError: true,
      );
      return false;
    }

    if (isSubmit && addedTyres.isEmpty) {
      showCommonDialog(
        title: 'No Tyres Added',
        message: 'Please add at least one tyre before submitting.',
        isError: true,
      );
      return false;
    }

    return true;
  }

  // ─── SUBMIT / SAVE ─────────────────────────────────────────────
  Future<void> submitForm({required bool isSubmit}) async {
    if (!validateForm(isSubmit: isSubmit)) return;

    if (isSubmitting.value || isSavingDraft.value) return;

    if (isSubmit) {
      isSubmitting.value = true;
    } else {
      isSavingDraft.value = true;
    }

    try {
      final formattedScrapDate = DateFormat('yyyy-MM-dd').format(orderDate.value);

      final payload = <String, dynamic>{
        'submit': isSubmit,
        'vendorId': selectedVendorId.value,
        'locationId': selectedLocationId.value,
        'storeId': selectedStoreId.value,
        'orderType': orderType.value,
        'noOfTyres': totalTyres,
        'balanceQty': balanceQty,
        'scrapDate': formattedScrapDate,
        'saleRemarks': remarksController.text.trim(),
        'tyres': addedTyres.map((t) {
          final tyreMap = <String, dynamic>{
            'tyreId': t['id']?.toString() ?? '',
            'remarks': t['remarks']?.toString() ?? '',
            'currentDepth': t['currentDepth'] != null
                ? (num.tryParse(t['currentDepth'].toString()) ?? t['currentDepth'])
                : null,
            'initialDepth': t['initialDepth'] != null
                ? (num.tryParse(t['initialDepth'].toString()) ?? t['initialDepth'])
                : null,
            'currentKm': t['currentKm'] != null
                ? (num.tryParse(t['currentKm'].toString()) ?? 0)
                : 0,
            'initialKm': t['initialKm'] != null
                ? (num.tryParse(t['initialKm'].toString()) ?? 0)
                : 0,
          };
          if (isScrap) {
            tyreMap['saleAmount'] = t['saleAmount'] != null
                ? (num.tryParse(t['saleAmount'].toString()) ?? t['saleAmount'])
                : 0;
          }
          final orderItemId = t['orderTyreItemId'] ?? t['orderItemId'];
          if (isEditMode.value && orderItemId != null && orderItemId.toString().isNotEmpty) {
            tyreMap['id'] = orderItemId.toString();
          }
          return tyreMap;
        }).toList(),
      };

      debugPrint('TyreScrapRetreadClaimFormController.submit payload: $payload');

      final response = isEditMode.value && editOrderId.value.isNotEmpty
          ? await _apiService.putJson(
              Endpoints.updateTyreOrder(editOrderId.value),
              payload,
            )
          : await _apiService.postJson(
              Endpoints.createTyreOrder(),
              payload,
            );

      debugPrint('TyreScrapRetreadClaimFormController.submit response: $response');

      if (response != null && response['status']?.toString().toLowerCase() == 'success') {
        Get.back(); // close the form screen

        if (Get.isRegistered<TyreScrapRetreadClaimController>()) {
          Get.find<TyreScrapRetreadClaimController>().fetch(reset: true);
        }

        final defaultMessage = isSubmit
            ? 'Tyre order submitted successfully'
            : (isEditMode.value ? 'Tyre order updated successfully' : 'Tyre order saved as draft successfully');
        final message = response['message']?.toString() ?? defaultMessage;
        Get.snackbar(
          'Success',
          message,
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF047857),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        final errorMsg = response?['message']?.toString() ?? 'Failed to save tyre order.';
        showCommonDialog(
          title: 'Error',
          message: errorMsg,
          isError: true,
        );
      }
    } catch (e) {
      debugPrint('Error submitting tyre order: $e');
      showCommonDialog(
        title: 'Error',
        message: 'An error occurred: $e',
        isError: true,
      );
    } finally {
      isSubmitting.value = false;
      isSavingDraft.value = false;
    }
  }

  // ─── LOAD DETAILS FOR EDIT ──────────────────────────────────────
  Future<void> loadOrderDetails(String orderId) async {
    isLoading.value = true;
    try {
      final payload = {
        "include": {
          "tyres": {
            "select": {
              "id": true,
              "tyreId": true,
              "remarks": true,
              "saleAmount": true,
              "currentDepth": true,
              "initialDepth": true,
              "currentKm": true,
              "initialKm": true,
              "tyre": {
                "select": {
                  "id": true,
                  "tyreNumber": true,
                  "make": true,
                  "model": true,
                  "size": true,
                  "totalKms": true,
                  "currentDepth": true,
                  "initialDepth": true,
                  "currentKm": true,
                  "initialKm": true,
                  "purchaseDate": true,
                  "currentCost": true,
                  "purchaseCost": true,
                  "life": true,
                  "stockStatus": {
                    "select": {
                      "id": true,
                      "status": true,
                      "nameCode": true,
                    }
                  },
                  "inventoryStatus": {
                    "select": {
                      "id": true,
                      "status": true,
                      "nameCode": true,
                    }
                  }
                }
              }
            }
          },
          "vendor": {
            "select": {
              "nameCode": true,
              "id": true,
            }
          },
          "store": {
            "select": {
              "storeName": true,
              "id": true,
            }
          },
          "location": {
            "select": {
              "nameCode": true,
              "id": true,
            }
          }
        }
      };

      debugPrint('Loading order details for $orderId with payload: $payload');

      final response = await _apiService.postJson(
        Endpoints.detailsOrderTyre(orderId),
        payload,
      );

      debugPrint('Order details response: $response');

      if (response != null && response['status']?.toString().toLowerCase() == 'success') {
        final orderData = (response['data'] is Map && response['data']['data'] is Map)
            ? response['data']['data']
            : (response['data'] is Map ? response['data'] : null);

        if (orderData != null) {
          _populateOrderData(orderData);
        }
      } else {
        final errorMsg = response?['message']?.toString() ?? 'Failed to load order details.';
        showCommonDialog(
          title: 'Error',
          message: errorMsg,
          isError: true,
        );
      }
    } catch (e) {
      debugPrint('Error loading order details: $e');
      showCommonDialog(
        title: 'Error',
        message: 'An error occurred while loading order details: $e',
        isError: true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _populateOrderData(Map<dynamic, dynamic> rawData) {
    final orderData = Map<String, dynamic>.from(rawData);

    // Order Type
    final type = orderData['orderType']?.toString() ?? 'Claim';
    orderType.value = type;

    // Location
    final locObj = orderData['location'] is Map ? orderData['location'] : null;
    selectedLocationId.value = orderData['locationId']?.toString() ?? locObj?['id']?.toString() ?? '';
    selectedLocationName.value = locObj?['nameCode']?.toString() ?? locObj?['name']?.toString() ?? '';

    // Store
    final storeObj = orderData['store'] is Map ? orderData['store'] : null;
    selectedStoreId.value = orderData['storeId']?.toString() ?? storeObj?['id']?.toString() ?? '';
    selectedStoreName.value = storeObj?['storeName']?.toString() ?? storeObj?['name']?.toString() ?? '';

    // Vendor
    final vendorObj = orderData['vendor'] is Map ? orderData['vendor'] : null;
    selectedVendorId.value = orderData['vendorId']?.toString() ?? vendorObj?['id']?.toString() ?? '';
    selectedVendorName.value = vendorObj?['nameCode']?.toString() ?? vendorObj?['name']?.toString() ?? '';

    // Total Tyres
    final noOfTyres = orderData['noOfTyres'];
    if (noOfTyres != null) {
      totalTyresController.text = noOfTyres.toString();
    }

    // Order Date / Scrap Date
    final dateStr = orderData['scrapDate']?.toString() ?? orderData['billDate']?.toString() ?? orderData['createdAt']?.toString();
    if (dateStr != null && dateStr.isNotEmpty) {
      try {
        final parsed = DateTime.parse(
          dateStr.contains(' ') && !dateStr.contains('T')
              ? dateStr.replaceFirst(' ', 'T')
              : dateStr,
        );
        orderDate.value = parsed;
      } catch (_) {}
    }

    // Remarks
    remarksController.text = orderData['saleRemarks']?.toString() ?? '';

    // Tyres List
    addedTyres.clear();
    final rawTyres = orderData['tyres'] as List? ?? [];
    for (final t in rawTyres) {
      if (t is Map) {
        final tyreObj = (t['tyre'] is Map ? Map<String, dynamic>.from(t['tyre']) : <String, dynamic>{});
        final merged = <String, dynamic>{
          ...tyreObj,
          'id': t['tyreId'] ?? tyreObj['id'] ?? t['id'],
          'orderTyreItemId': t['id'],
          'remarks': t['remarks']?.toString() ?? '',
          'saleAmount': t['saleAmount'],
          'currentDepth': t['currentDepth'] ?? tyreObj['currentDepth'],
          'initialDepth': t['initialDepth'] ?? tyreObj['initialDepth'],
          'currentKm': t['currentKm'] ?? tyreObj['currentKm'],
          'initialKm': t['initialKm'] ?? tyreObj['initialKm'],
        };
        addedTyres.add(merged);
      }
    }

    // Refresh dropdown version counters to reflect pre-selected values
    locationDropdownVersion.value++;
    storeDropdownVersion.value++;
    vendorDropdownVersion.value++;
    tyreDropdownVersion.value++;

    update();
  }
}
