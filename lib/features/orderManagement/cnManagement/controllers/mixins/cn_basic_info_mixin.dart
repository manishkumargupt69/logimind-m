import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/constants/hardcode.dart';
import 'package:transportation/core/enums/form_type.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/features/orderManagement/cnManagement/filter/cn_filter.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/additional_service_entry.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/article_model.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/booking_option.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/customer_option.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/lookup_entry.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/named_option.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/ship_point_option.dart';
import '../cn_form_utils.dart';
import '../article_controller.dart';

mixin CnBasicInfoMixin on GetxController {
  ApiService get _apiService => Get.find<ApiService>();

  // ── CN type ──────────────────────────────────────────────────────────────
  final cnTypes = CNManagement.cnTypeHardcode.obs;
  final cnTypeOptions = <LookupEntry>[].obs;
  final selectedCnTypeId = RxnString();
  final isLoadingCnType = false.obs;

  // ── Service / sub-service ─────────────────────────────────────────────────
  final services = CNManagement.serviceTypes.obs;
  final subServices = <String>[].obs;
  final isLoadingService = false.obs;
  final serviceOptions = <Map<String, dynamic>>[].obs;
  final selectedServiceId = RxnString();
  final selectedSubServices = <String>[].obs;
  final subServiceDetailsByName = <String, Map<String, dynamic>>{}.obs;

  // ── Additional services (managed by service selection, consumed by exec plan)
  final additionalServices = <AdditionalServiceEntry>[].obs;

  // ── Load weight UOMs ──────────────────────────────────────────────────────
  final loadWeightUoms = <String>['KG', 'Ton'].obs;
  final isLoadingLoadWeightUoms = false.obs;

  // ── Risk cover ───────────────────────────────────────────────────────────
  final riskCovers = <String>[].obs;
  final riskCoverOptions = <LookupEntry>[].obs;
  final selectedRiskCoverId = RxnString();
  final isLoadingRiskCover = false.obs;

  // ── BR status ─────────────────────────────────────────────────────────────
  final brStatuses = <String>[].obs;
  final brStatusOptions = <LookupEntry>[].obs;
  final selectedBrStatusId = RxnString();
  final isLoadingBrStatus = false.obs;

  // ── Customer ──────────────────────────────────────────────────────────────
  final customers = <String>[].obs;
  final isLoadingCustomer = false.obs;
  final customerOptions = <CustomerOption>[].obs;
  final selectedCustomerId = RxnString();
  final customerCode = RxnString();
  final isCustomerPrePrinted = false.obs;
  final isCnPrePrinted = false.obs;
  final cnNumberController = TextEditingController();
  String? _lastCheckedPrePrintedCustId;
  String? _lastCheckedPrePrintedDateStr;
  bool _isCheckingPrePrinted = false;

  Future<void> fetchPrePrintedStatus({bool force = false}) async {
    final custId = selectedCustomerId.value;
    if (custId == null || custId.isEmpty) {
      isCustomerPrePrinted.value = false;
      return;
    }
    final selectedDate = (formType.value == FormType.bookingRequest)
        ? bookingRequestDate.value
        : cnDate.value;
    final dateStr =
        "${selectedDate.year.toString().padLeft(4, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";
    if (!force &&
        _lastCheckedPrePrintedCustId == custId &&
        _lastCheckedPrePrintedDateStr == dateStr) {
      return;
    }
    if (_isCheckingPrePrinted) return;
    _isCheckingPrePrinted = true;
    try {
      final payload = {
        "customerId": custId,
        "date": dateStr,
      };
      final res = await _apiService.postJson(Endpoints.checkPrePrinted(), payload);
      if (res is Map && (res['status'] == 'success' || res['success'] == true)) {
        final data = res['data'];
        if (data is Map) {
          final ghu = data['ghu'] == true || data['prePrinted'] == true;
          isCustomerPrePrinted.value = ghu;

          final cn = data['cn'] == true;
          isCnPrePrinted.value = cn;
          if (!cn) {
            cnNumberController.clear();
          }

          _lastCheckedPrePrintedCustId = custId;
          _lastCheckedPrePrintedDateStr = dateStr;
        }
      }
    } catch (e) {
      log('Error checking pre-printed status: $e');
    } finally {
      _isCheckingPrePrinted = false;
    }
  }

  // ── Booking ───────────────────────────────────────────────────────────────
  final bookings = <String>[].obs;
  final isLoadingBookingList = false.obs;
  final bookingOptions = <BookingOption>[].obs;
  final selectedBookingId = RxnString();
  final booking = RxnString();
  final isLoadingBookingDetails = false.obs;
  final relatedBrCnItems = <Map<String, dynamic>>[].obs;

  // ── Articles ──────────────────────────────────────────────────────────────
  final articles = <ArticleItem>[].obs;

  // ── Contract ──────────────────────────────────────────────────────────────
  final contracts = <String>[].obs;
  final isLoadingContract = false.obs;
  final contractOptions = <NamedOption>[].obs;
  final selectedContractId = RxnString();

  // ── Consignor / consignee ─────────────────────────────────────────────────
  final consignors = <String>[].obs;
  final isLoadingConsignor = false.obs;
  final consignorOptions = <ShipPointOption>[].obs;
  final selectedConsignorId = RxnString();
  final consignees = <String>[].obs;
  final selectedConsigneeId = RxnString();

  // ── Branches ──────────────────────────────────────────────────────────────
  final branches = <String>[].obs;
  final branchIdByName = <String, String>{}.obs;
  final bookingBranch = ''.obs;
  final servingBranch = RxnString();
  final deliveryBranch = RxnString();
  final bookingBranchId = RxnString();
  final servingBranchId = RxnString();
  final deliveryBranchId = RxnString();

  // ── Display values ────────────────────────────────────────────────────────
  final cnType = RxnString();
  final customer = RxnString();
  final selectedBillingPartyId = RxnString();
  final billingParty = RxnString();
  final billingParties = <String>[].obs;
  final billingPartyOptions = <NamedOption>[].obs;
  final isLoadingBillingParty = false.obs;
  final contract = RxnString();
  final consignor = RxnString();
  final consignee = RxnString();
  final service = RxnString();
  final subService = RxnString();
  final loadWeightUom = RxnString('KG');
  final riskCover = RxnString();

  // ── Vehicle type ──────────────────────────────────────────────────────────
  final vehicleTypes = <String>[].obs;
  final vehicleTypeOptions = <NamedOption>[].obs;
  final isLoadingVehicleType = false.obs;
  final selectedVehicleTypeId = RxnString();
  final vehicleType = RxnString();

  // ── Dates ─────────────────────────────────────────────────────────────────
  final cnDate = DateTime.now().obs;
  final pickupDate = DateTime.now().obs;
  final rddDate = Rxn<DateTime>();
  final eddDate = Rxn<DateTime>();

  // ── Text controllers ──────────────────────────────────────────────────────
  final consignorAddressController = TextEditingController();
  final consigneeAddressController = TextEditingController();
  final remarksController = TextEditingController();
  final riskCoverAmountController = TextEditingController();
  final loadWeightController = TextEditingController();

  // ── Flags ─────────────────────────────────────────────────────────────────
  final consigneePickup = false.obs;
  final dropByConsignor = false.obs;

  // Flow Type Selector
  final formType = FormType.cn.obs;

  // Booking Request unique controllers
  late final TextEditingController customerRefController;
  final bookingRequestDate = DateTime.now().obs;
  // Lifecycle initialization helper
  void initFormTypeControllers(FormType type) {
    formType.value = type;
    if (type == FormType.bookingRequest) {
      customerRefController = TextEditingController();
    }
  }
  void disposeFormTypeControllers() {
    if (formType.value == FormType.bookingRequest) {
      // customerRefController.dispose();
    }
  }
  // Security Helper: Sanitizes text input to prevent XSS/SQL Injection-like payloads
  String sanitizeInput(String input) {
    return input.replaceAll(RegExp(r'[<>&"\x00-\x1F\x7F-\x9F]'), '').trim();
  }


  // ── Helpers ───────────────────────────────────────────────────────────────

  void ensureStringOption(RxList<String> list, String? value) {
    final v = value?.trim();
    if (v == null || v.isEmpty) return;
    if (!list.contains(v)) list.add(v);
  }

  void ensureBranchOption(String? branchName, String? branchId) {
    final v = branchName?.trim();
    if (v == null || v.isEmpty) return;
    if (!branches.contains(v)) branches.add(v);
    final id = branchId?.trim();
    if (id != null && id.isNotEmpty) branchIdByName[v] = id;
  }

  void setArticles(List<ArticleItem> newArticles) {
    articles.assignAll(newArticles);
    update();
  }

  Map<String, dynamic> buildArticlesPayload() {
    return {
      "articles": articles.map((a) {
        String catId = a.details?.articleCategoryId ?? '';
        String locId = a.details?.articleLocationId ?? '';

        if (Get.isRegistered<ArticleController>()) {
          final ac = Get.find<ArticleController>();
          if (catId.isEmpty && a.articleCategory.isNotEmpty) {
            final found = ac.articleCategories.firstWhereOrNull(
              (c) => c['value']?.toLowerCase().trim() == a.articleCategory.toLowerCase().trim(),
            );
            if (found != null) catId = found['id'] ?? '';
          }
          if (locId.isEmpty && a.articleLocation.isNotEmpty) {
            final found = ac.articleLocations.firstWhereOrNull(
              (l) => l['value']?.toLowerCase().trim() == a.articleLocation.toLowerCase().trim(),
            );
            if (found != null) locId = found['id'] ?? '';
          }
        }

        final resolvedLoc = locId.isNotEmpty ? locId : (a.articleLocation.isNotEmpty ? a.articleLocation : null);
        final resolvedCat = catId.isNotEmpty ? catId : (a.articleCategory.isNotEmpty ? a.articleCategory : null);

        return {
          "articleId": a.id,
          "articleName": a.articleName,
          "articleCategory": resolvedCat,
          "articleCategoryId": catId.isNotEmpty ? catId : null,
          "categoryName": a.articleCategory,
          "articleLocation": resolvedLoc,
          "articleLocationId": locId.isNotEmpty ? locId : null,
          "locationName": a.articleLocation,
          "packingRequired": a.packingRequired || (a.details?.cratingRequired ?? false),
          "quantity": a.quantity,
          "unitPrice": a.unitPrice,
          "totalPrice": a.totalPrice,
        };
      }).toList(),
    };
  }

  // ── Branch loading ────────────────────────────────────────────────────────

  Future<void> loadSelectedBranch() async {
    final id = await StorageHelper.getSelectedBranchId();
    final name = await StorageHelper.getSelectedBranch();
    bookingBranchId.value = id;
    if (name != null && name.trim().isNotEmpty) {
      bookingBranch.value = name.trim();
    }
    update();
  }

  // ── Date pickers ──────────────────────────────────────────────────────────

  Future<void> pickDate(
    Rx<DateTime?> target,
    DateTime initial,
    BuildContext context, {
    bool futureOnly = false,
  }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: futureOnly ? today : DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) target.value = picked;
  }

  Future<void> pickDateNonNull(
      Rx<DateTime> target,
      DateTime initial,
      BuildContext context, {
        bool futureOnly = false,
      }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: futureOnly ? today : DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      target.value = picked;
      if (target == pickupDate) {
        recalculateEddAndRdd();
      }
      if (target == cnDate || target == bookingRequestDate) {
        fetchPrePrintedStatus(force: true);
      }
    }
  }

  // ── CN type ───────────────────────────────────────────────────────────────

  Future<void> fetchCnTypes() async {
    try {
      isLoadingCnType.value = true;
      final uri = Endpoints.searchGeneralCode();
      final body = {
        "sortBy": "codeValue",
        "sortOrder": "asc",
        "filters": {
          "codeType": {"equals": "CNTYPE"},
        },
      };
      final response = await _apiService.postJson(uri, body);
      if (response != null && response['data'] != null) {
        final List<dynamic> list = response['data']['data'] ?? [];
        final mapped = list
            .map(
              (e) => LookupEntry(
                id: e['id']?.toString() ?? '',
                value: e['codeValue']?.toString() ?? '',
              ),
            )
            .where((e) => e.id.isNotEmpty && e.value.isNotEmpty)
            .toList();
        if (mapped.isNotEmpty) {
          cnTypeOptions.assignAll(mapped);
          cnTypes.assignAll(mapped.map((e) => e.value).toList());
          if (cnType.value != null) selectCnTypeByValue(cnType.value);
        }
      }
    } catch (e) {
      // Keep defaults on error
    } finally {
      isLoadingCnType.value = false;
      update();
    }
  }

  void selectCnTypeByValue(String? value) {
    if (value == null) {
      cnType.value = null;
      selectedCnTypeId.value = null;
      update();
      return;
    }
    cnType.value = value;
    final found = cnTypeOptions.firstWhereOrNull((e) => e.value == value);
    selectedCnTypeId.value = found?.id;
    update();
  }

  // ── Customer ──────────────────────────────────────────────────────────────

  Future<void> fetchCustomers() async {
    try {
      isLoadingCustomer.value = true;
      final uri = Endpoints.searchCustomer();
      final response = await _apiService.postJson(
        uri,
        CNManagementFilter.fetchCustomers,
      );
      if (response != null && response['data'] != null) {
        final List<dynamic> list = response['data']['data'] ?? [];
        final mapped = list
            .map(
              (e) => CustomerOption(
                id: e['id']?.toString() ?? '',
                name: e['nameCode']?.toString() ?? e['name']?.toString() ?? '',
                plainName: e['name']?.toString() ?? '',
                code: e['code']?.toString() ?? e['customerCode']?.toString() ?? '',
                prePrinted: e['prePrinted'] == true,
              ),
            )
            .where((e) => e.id.isNotEmpty && e.name.isNotEmpty)
            .toList();
        customerOptions.assignAll(mapped);
        customers.assignAll(mapped.map((e) => e.name).toList());
      }
    } catch (e) {
      // Ignore; rely on empty list or previously cached
    } finally {
      isLoadingCustomer.value = false;
      update();
    }
  }

  void selectCustomerByName(String? name) {
    if (name == null) {
      selectedCustomerId.value = null;
      customer.value = null;
      customerCode.value = null;
      isCustomerPrePrinted.value = false;
      isCnPrePrinted.value = false;
      cnNumberController.clear();
      selectedBillingPartyId.value = null;
      billingParty.value = null;
      selectedBookingId.value = null;
      booking.value = null;
      bookingOptions.clear();
      bookings.clear();
      selectedVehicleTypeId.value = null;
      vehicleType.value = null;
      servingBranch.value = null;
      deliveryBranch.value = null;
      update();
      return;
    }
    final found = customerOptions.firstWhereOrNull((e) => e.name == name);
    selectedCustomerId.value = found?.id;
    customer.value = name;
    customerCode.value = found?.code;
    isCustomerPrePrinted.value = false;
    isCnPrePrinted.value = false;
    cnNumberController.clear();
    log('Selecting customer "$name" with id: ${selectedCustomerId.value}');

    if (selectedCustomerId.value != null &&
        selectedCustomerId.value!.isNotEmpty) {
      selectedBookingId.value = null;
      booking.value = null;
      bookingOptions.clear();
      bookings.clear();
      selectedVehicleTypeId.value = null;
      vehicleType.value = null;
      contracts.clear();
      contractOptions.clear();
      contract.value = null;
      selectedContractId.value = null;
      update();
      fetchBookingList(customerId: selectedCustomerId.value!);
      fetchContracts(customerId: selectedCustomerId.value!);
      fetchBillingParties(customerId: selectedCustomerId.value!);
      consignors.clear();
      fetchPrePrintedStatus(force: true);
      consignorOptions.clear();
      consignor.value = null;
      selectedConsignorId.value = null;
      consignorAddressController.text = '';
      servingBranch.value = null;
      fetchConsignors(customerId: selectedCustomerId.value!);
      consignees.clear();
      consignee.value = null;
      selectedConsigneeId.value = null;
      consigneeAddressController.text = '';
      deliveryBranch.value = null;
    } else {
      selectedBookingId.value = null;
      booking.value = null;
      billingParties.clear();
      billingPartyOptions.clear();
      selectedBillingPartyId.value = null;
      billingParty.value = null;
      bookingOptions.clear();
      bookings.clear();
      selectedVehicleTypeId.value = null;
      vehicleType.value = null;
      contracts.clear();
      contractOptions.clear();
      contract.value = null;
      selectedContractId.value = null;
      servingBranch.value = null;
      deliveryBranch.value = null;
      update();
    }
  }

  // ── Booking ───────────────────────────────────────────────────────────────

  Future<void> fetchBookingList({required String customerId}) async {
    if (isLoadingBookingList.value) return;
    try {
      isLoadingBookingList.value = true;
      final uri = Endpoints.searchBooking();
      final body = CNManagementFilter.fetchBookingList(customerId);
      final response = await _apiService.postJson(uri, body);
      final data = (response is Map) ? response['data'] : null;
      final raw = (data is Map) ? data['data'] : null;
      final list = raw is List ? raw : const <dynamic>[];
      final mapped = list
          .whereType<Map>()
          .map(
            (e) => BookingOption(
              id: e['id']?.toString() ?? '',
              bookingNo: e['bookingNo']?.toString() ?? '',
            ),
          )
          .where((e) => e.id.isNotEmpty && e.bookingNo.isNotEmpty)
          .toList();
      bookingOptions.assignAll(mapped);
      bookings.assignAll(mapped.map((e) => e.bookingNo).toList());
    } catch (_) {
      bookingOptions.clear();
      bookings.clear();
    } finally {
      isLoadingBookingList.value = false;
      update();
    }
  }

  Future<void> selectBookingByNo(String? bookingNo) async {
    if (bookingNo == null || bookingNo.trim().isEmpty) {
      selectedBookingId.value = null;
      booking.value = null;
      selectedVehicleTypeId.value = null;
      vehicleType.value = null;
      update();
      return;
    }
    final found = bookingOptions.firstWhereOrNull(
      (e) => e.bookingNo == bookingNo,
    );
    final id = found?.id ?? '';
    selectedBookingId.value = id.isEmpty ? null : id;
    booking.value = bookingNo;
    update();
    if (id.isEmpty) {
      relatedBrCnItems.clear();
      return;
    }
    await _loadBookingDetails(id);
  }

  Future<void> _loadBookingDetails(String bookingId) async {
    if (isLoadingBookingDetails.value) return;
    try {
      isLoadingBookingDetails.value = true;
      update();
      final uri = Endpoints.detailsBooking(bookingId);
      final response = await _apiService.postJson(
        uri,
        CNManagementFilter.fetchBookingDetails,
      );
      if (response is Map && response['status'] == 'success') {
        final data = response['data'];
        if (data is Map && data['data'] is Map) {
          _applyBookingDetails(Map<String, dynamic>.from(data['data'] as Map));

          // Clear contract rate cache key to force a fresh fetch
          if (this is dynamic) {
            try {
              (this as dynamic).clearContractRateCacheKey();
            } catch (_) {}
          }

          Future.microtask(() {
            if (this is dynamic) {
              try {
                (this as dynamic).checkAndFetchContractRate();
              } catch (_) {}
            }
          });
        }
      }
    } catch (e) {
      SnackbarHelper.showError('Failed to load booking: $e');
    } finally {
      isLoadingBookingDetails.value = false;
      update();
    }
  }

  void _applyBookingDetails(Map<String, dynamic> data) {
    final contractId = data['customerContractId']?.toString() ?? '';
    final contractName = (data['customerContract'] is Map
        ? (data['customerContract']['nameCode']?.toString() ?? '')
        : '');
    if (contractId.isNotEmpty) {
      selectedContractId.value = contractId;
      final found = contractOptions.firstWhereOrNull((e) => e.id == contractId);
      final name = (found?.name ?? contractName).trim();
      ensureStringOption(contracts, name);
      contract.value = name.isEmpty ? null : name;
    }

    final bookingBranchName = (data['bookingBranch'] is Map
        ? data['bookingBranch']['nameCode']?.toString()
        : null);
    final bookingBranchIdFromApi = (data['bookingBranch'] is Map
        ? data['bookingBranch']['id']?.toString()
        : null);
    if (bookingBranchIdFromApi != null && bookingBranchIdFromApi.isNotEmpty) {
      bookingBranchId.value = bookingBranchIdFromApi;
    }
    if (bookingBranchName != null && bookingBranchName.trim().isNotEmpty) {
      bookingBranch.value = bookingBranchName.trim();
    }

    final servingBranchName = (data['servingBranch'] is Map
        ? data['servingBranch']['nameCode']?.toString()
        : null);
    final servingBranchIdFromApi = (data['servingBranch'] is Map
        ? data['servingBranch']['id']?.toString()
        : null);
    ensureBranchOption(servingBranchName, servingBranchIdFromApi);
    if (servingBranchName != null && servingBranchName.trim().isNotEmpty) {
      servingBranch.value = servingBranchName.trim();
      servingBranchId.value = servingBranchIdFromApi;
    }

    final deliveryBranchName = (data['deliveryBranch'] is Map
        ? data['deliveryBranch']['nameCode']?.toString()
        : null);
    final deliveryBranchIdFromApi = (data['deliveryBranch'] is Map
        ? data['deliveryBranch']['id']?.toString()
        : null);
    ensureBranchOption(deliveryBranchName, deliveryBranchIdFromApi);
    if (deliveryBranchName != null && deliveryBranchName.trim().isNotEmpty) {
      deliveryBranch.value = deliveryBranchName.trim();
      deliveryBranchId.value = deliveryBranchIdFromApi;
    }

    final consignorId = data['consignorId']?.toString() ?? '';
    if (consignorId.isNotEmpty) {
      final found = consignorOptions.firstWhereOrNull((e) => e.id == consignorId);
      final name = (found?.name ?? data['consignorName']?.toString() ?? '').trim();
      ensureStringOption(consignors, name);
      selectedConsignorId.value = consignorId;
      consignor.value = name.isEmpty ? null : name;
      consignorAddressController.text =
          data['consignorAddress']?.toString() ?? found?.address ?? '';
      final origin = found?.pickupBranchNameCode;
      final originId = found?.pickupBranchId;
      if (origin != null && origin.trim().isNotEmpty) {
        ensureBranchOption(origin, originId);
        servingBranch.value = origin.trim();
        servingBranchId.value = originId;
      }
    }

    final consigneeId = data['consigneeId']?.toString() ?? '';
    if (consigneeId.isNotEmpty) {
      final found = consignorOptions.firstWhereOrNull((e) => e.id == consigneeId);
      final name = (found?.name ?? data['consigneeName']?.toString() ?? '').trim();
      ensureStringOption(consignees, name);
      selectedConsigneeId.value = consigneeId;
      consignee.value = name.isEmpty ? null : name;
      consigneeAddressController.text =
          data['consigneeAddress']?.toString() ?? found?.address ?? '';
      final dest = found?.deliveryBranchNameCode;
      final destId = found?.deliveryBranchId;
      if (dest != null && dest.trim().isNotEmpty) {
        ensureBranchOption(dest, destId);
        deliveryBranch.value = dest.trim();
        deliveryBranchId.value = destId;
      }
    }

    final pickupDt = parseServerDateTime(
      data['pickupDateTime'] ?? data['brDateTime'],
    );
    if (pickupDt != null) pickupDate.value = pickupDt;
    rddDate.value = cnDateOnly(parseServerDateTime(data['rdd']));
    eddDate.value = cnDateOnly(parseServerDateTime(data['edd']));

    if (data.containsKey('dropByConsignor') && data['dropByConsignor'] != null) {
      final val = data['dropByConsignor'];
      dropByConsignor.value = val == true || val == 'true' || val == 1;
    } else {
      final needPickup = data['needPickup'];
      if (needPickup is bool) {
        dropByConsignor.value = !needPickup;
      } else if (needPickup != null) {
        dropByConsignor.value = needPickup != true && needPickup != 'true' && needPickup != 1;
      }
    }
    final pickupByConsignee = data['pickupByConsignee'];
    if (pickupByConsignee != null) {
      consigneePickup.value = pickupByConsignee == true || pickupByConsignee == 'true' || pickupByConsignee == 1;
    }

    final loadWeight = data['loadWeight'];
    if (loadWeight != null) loadWeightController.text = loadWeight.toString();
    final uom = data['loadWeightUom']?.toString();
    ensureStringOption(loadWeightUoms, uom);
    if (uom != null && uom.trim().isNotEmpty) loadWeightUom.value = uom.trim();

    final riskId = data['riskCoverId']?.toString() ?? '';
    if (riskId.isNotEmpty) {
      selectedRiskCoverId.value = riskId;
      final found = riskCoverOptions.firstWhereOrNull((e) => e.id == riskId);
      if (found != null && found.value.isNotEmpty) {
        ensureStringOption(riskCovers, found.value);
        riskCover.value = found.value;
      }
    }
    final riskAmt = data['riskCoverAmount'];
    if (riskAmt != null) riskCoverAmountController.text = riskAmt.toString();
    remarksController.text = data['remarks']?.toString() ?? '';

    final serviceId = data['transportServiceTypeId']?.toString() ?? '';
    if (serviceId.isNotEmpty) {
      final found = serviceOptions.firstWhereOrNull((e) => e['id'] == serviceId);
      final name = found?['name']?.toString();
      if (name != null && name.trim().isNotEmpty) selectServiceByName(name.trim());
    }

    final vehicle = data['vehicleType'];
    final vehicleId = (vehicle is Map ? vehicle['id'] : null)?.toString().trim();
    final vehicleName =
        (vehicle is Map ? vehicle['vehicleType'] : null)?.toString().trim();
    selectedVehicleTypeId.value =
        (vehicleId != null && vehicleId.isNotEmpty) ? vehicleId : null;
    if (vehicleName != null && vehicleName.isNotEmpty) {
      ensureStringOption(vehicleTypes, vehicleName);
      vehicleType.value = vehicleName;
    } else {
      vehicleType.value = null;
    }

    final transportSubs = data['transportSubService'];
    final subNames = <String>[];
    if (transportSubs is List) {
      for (final it in transportSubs) {
        final sub = (it is Map ? it['subService'] : null);
        final n = (sub is Map ? sub['name'] : null)?.toString().trim();
        if (n != null && n.isNotEmpty) subNames.add(n);
      }
    }
    if (subNames.isNotEmpty) {
      final available = subNames.where((n) => subServices.contains(n)).toList();
      setSelectedSubServices(available);
    }

    final bId = data['id']?.toString() ?? selectedBookingId.value ?? '';
    final bNo = data['bookingNo']?.toString() ?? booking.value ?? '';
    if (bNo.isNotEmpty || bId.isNotEmpty) {
      relatedBrCnItems.assignAll([
        {
          'id': bId,
          'number': bNo.isNotEmpty ? bNo : bId,
          'type': 'BR',
        }
      ]);
    }

    update();
  }

  // ── Vehicle types ─────────────────────────────────────────────────────────

  Future<void> fetchVehicleTypes() async {
    try {
      isLoadingVehicleType.value = true;
      final uri = Endpoints.searchVehicleType();
      const baseBody = {
        "limit": 50,
        "sortBy": "vehicleType",
        "sortOrder": "asc",
        "filters": <String, dynamic>{},
      };

      final first = await _apiService.postJson(uri, {...baseBody, "page": 1});
      if (first == null || first['data'] == null) return;

      final dataObj = first['data'] as Map;
      final totalPages = (dataObj['totalPages'] as num?)?.toInt() ?? 1;
      final all = List<dynamic>.from((dataObj['data'] as List?) ?? []);

      if (totalPages > 1) {
        final rest = await Future.wait(
          List.generate(
            totalPages - 1,
            (i) => _apiService.postJson(uri, {...baseBody, "page": i + 2}),
          ),
        );
        for (final r in rest) {
          if (r is Map && r['data'] is Map) {
            final d = r['data']['data'];
            if (d is List) all.addAll(d);
          }
        }
      }

      final mapped = all
          .map(
            (e) => NamedOption(
              id: e['id']?.toString() ?? '',
              name: e['vehicleType']?.toString() ?? '',
            ),
          )
          .where((e) => e.id.isNotEmpty && e.name.isNotEmpty)
          .toList();
      vehicleTypeOptions.assignAll(mapped);
      vehicleTypes.assignAll(mapped.map((e) => e.name).toList());
    } catch (e) {
      // Keep existing list on error
    } finally {
      isLoadingVehicleType.value = false;
      update();
    }
  }

  void selectVehicleType(String? value) {
    final v = value?.trim();
    if (v == null || v.isEmpty) {
      vehicleType.value = null;
      selectedVehicleTypeId.value = null;
    } else {
      vehicleType.value = v;
      final found = vehicleTypeOptions.firstWhereOrNull((e) => e.name == v);
      selectedVehicleTypeId.value = found?.id;
    }
    update();
  }

  // ── Contracts ─────────────────────────────────────────────────────────────

  Future<void> fetchContracts({required String customerId}) async {
    log('Fetching contracts for customerId: $customerId');
    try {
      isLoadingContract.value = true;
      final uri = Endpoints.searchContract();

      final includeBlock = {
        "rateCharts": {
          "include": {
            "service": {
              "select": {"nameCode": true}
            },
            "chargeType": {
              "select": {"nameCode": true}
            },
            "subService": {
              "select": {"name": true}
            },
            "materialType": {
              "select": {"nameCode": true}
            },
            "vehicleType": {
              "select": {"vehicleType": true}
            }
          }
        },
        "ntRateCharts": {
          "include": {
            "service": {
              "select": {"nameCode": true}
            },
            "chargeType": {
              "select": {"nameCode": true}
            },
            "subService": {
              "select": {"name": true}
            },
            "materialType": {
              "select": {"nameCode": true}
            }
          }
        }
      };

      final withCustomer = {
        "page": 1,
        "limit": 100,
        "sortBy": "nameCode",
        "sortOrder": "asc",
        "filters": {
          "customerId": customerId,
          "status": {"codeValue": "Approved"}
        },
        "include": includeBlock
      };

      var response = await _apiService.postJson(uri, withCustomer);
      log('fetchContracts response (with customer): $response');
      List<dynamic> list = [];
      if (response != null && response['data'] != null) {
        list = response['data']['data'] ?? [];
      }

      if (list.isEmpty) {
        final fallbackBody = {
          "page": 1,
          "limit": 100,
          "sortBy": "nameCode",
          "sortOrder": "asc",
          "filters": {
            "standardContract": true,
            "type": "SELL",
            "status": {"codeValue": "Approved"}
          },
          "include": includeBlock
        };
        response = await _apiService.postJson(uri, fallbackBody);
        log('fetchContracts response (fallback standard SELL): $response');
        if (response != null && response['data'] != null) {
          list = response['data']['data'] ?? [];
        }
      }

      final mapped = list
          .map(
            (e) => NamedOption(
          id: e['id']?.toString() ?? '',
          name: e['nameCode']?.toString() ??
              e['contractName']?.toString() ??
              '',
        ),
      )
          .where((e) => e.id.isNotEmpty && e.name.isNotEmpty)
          .toList();

      contractOptions.assignAll(mapped);
      contracts.assignAll(mapped.map((e) => e.name).toList());
      if (mapped.isNotEmpty) {
        selectedContractId.value = mapped.first.id;
        contract.value = mapped.first.name;
      } else {
        selectedContractId.value = null;
        contract.value = null;
      }
    } catch (e) {
      // Leave contracts empty on error
    } finally {
      isLoadingContract.value = false;
      update();
    }
  }

  void selectContractByName(String? name) {
    if (name == null) {
      selectedContractId.value = null;
      contract.value = null;
      update();
      return;
    }
    final found = contractOptions.firstWhereOrNull((e) => e.name == name);
    selectedContractId.value = found?.id;
    contract.value = name;
    update();
  }

  // ── Consignors / consignees ───────────────────────────────────────────────

  Future<void> fetchConsignors({required String customerId}) async {
    try {
      isLoadingConsignor.value = true;
      final uri = Endpoints.searchShipPoint();
      final body = CNManagementFilter.fetchConsignors(customerId);
      final response = await _apiService.postJson(uri, body);
      List<dynamic> list = [];
      if (response != null && response['data'] != null) {
        list = response['data']['data'] ?? [];
      }
      final mapped = list
          .map((e) {
            final id = e['id']?.toString() ?? '';
            final name =
                e['nameCode']?.toString() ?? e['name']?.toString() ?? '';
            final addr1 = e['address1']?.toString() ?? '';
            final addr2 = e['address2']?.toString() ?? '';
            final city = e['city']?['name']?.toString() ?? '';
            final state = e['state']?['name']?.toString() ?? '';
            final pin = e['postalCode']?['code']?.toString() ?? '';
            final address = [addr1, addr2, city, state, pin]
                .where((s) => s.isNotEmpty)
                .join(', ');

            final clientWiseCity =
                (e['city']?['clientWiseCity'] as List<dynamic>?) ?? const [];
            final firstCity = clientWiseCity.isNotEmpty
                ? clientWiseCity.first as Map?
                : null;
            final pickupBranch = firstCity?['pickupBranch'] as Map?;
            final deliveryBranch = firstCity?['deliveryBranch'] as Map?;

            return ShipPointOption(
              id: id,
              name: name,
              address: address,
              email: e['email']?.toString() ?? '',
              mobile: e['mobile']?.toString() ?? '',
              code: e['code']?.toString() ?? '',
              pickupBranchNameCode:
                  pickupBranch?['nameCode']?.toString() ?? '',
              pickupBranchId: pickupBranch?['id']?.toString() ?? '',
              deliveryBranchNameCode:
                  deliveryBranch?['nameCode']?.toString() ?? '',
              deliveryBranchId: deliveryBranch?['id']?.toString() ?? '',
            );
          })
          .where((e) => e.id.isNotEmpty && e.name.isNotEmpty)
          .toList();
      consignorOptions.assignAll(mapped);
      consignors.assignAll(mapped.map((e) => e.name).toList());
      consignees.assignAll(consignors);
      selectedConsignorId.value = null;
      consignor.value = null;
      consignorAddressController.text = '';
      servingBranch.value = null;
      servingBranchId.value = null;
    } catch (e) {
      debugPrint('Error loading consignors: $e');
    } finally {
      isLoadingConsignor.value = false;
      update();
    }
  }

  void selectConsignorByName(String? name) {
    if (name == null) {
      selectedConsignorId.value = null;
      consignor.value = null;
      consignorAddressController.text = '';
      servingBranch.value = null;
      servingBranchId.value = null;
      update();
      return;
    }
    final found = consignorOptions.firstWhereOrNull((e) => e.name == name);
    if (selectedConsigneeId.value != null && selectedConsigneeId.value == found?.id) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Consignor and Consignee cannot be the same.',
        isError: true,
      );
      selectedConsignorId.value = null;
      consignor.value = null;
      consignorAddressController.text = '';
      servingBranch.value = null;
      servingBranchId.value = null;
      update();
      return;
    }
    selectedConsignorId.value = found?.id;
    consignor.value = name;
    consignorAddressController.text = found?.address ?? '';
    final origin = found?.pickupBranchNameCode;
    final originId = found?.pickupBranchId;
    if (origin != null && origin.isNotEmpty) {
      ensureBranchOption(origin, originId);
      servingBranch.value = origin;
      servingBranchId.value = originId;
    }
    update();
  }

  void selectConsigneeByName(String? name) {
    if (name == null) {
      selectedConsigneeId.value = null;
      consignee.value = null;
      consigneeAddressController.text = '';
      deliveryBranch.value = null;
      deliveryBranchId.value = null;
      update();
      return;
    }
    final found = consignorOptions.firstWhereOrNull((e) => e.name == name);
    if (selectedConsignorId.value != null && selectedConsignorId.value == found?.id) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Consignor and Consignee cannot be the same.',
        isError: true,
      );
      selectedConsigneeId.value = null;
      consignee.value = null;
      consigneeAddressController.text = '';
      deliveryBranch.value = null;
      deliveryBranchId.value = null;
      update();
      return;
    }
    selectedConsigneeId.value = found?.id;
    consignee.value = name;
    consigneeAddressController.text = found?.address ?? '';
    final dest = found?.deliveryBranchNameCode;
    final destId = found?.deliveryBranchId;
    if (dest != null && dest.isNotEmpty) {
      ensureBranchOption(dest, destId);
      deliveryBranch.value = dest;
      deliveryBranchId.value = destId;
    }
    update();
  }

  // ── Services ──────────────────────────────────────────────────────────────

  Future<void> fetchServices() async {
    try {
      isLoadingService.value = true;
      final uri = Endpoints.searchService();
      final response = await _apiService.postJson(
        uri,
        CNManagementFilter.fetchServices,
      );
      if (response != null && response['data'] != null) {
        final List<dynamic> list = response['data']['data'] ?? [];
        final mapped = list
            .map((e) {
              final id = e['id']?.toString() ?? '';
              final name =
                  e['serviceName']?['nameCode']?.toString() ??
                  e['serviceCode']?.toString() ??
                  '';
              final subs = (e['SubService'] as List<dynamic>? ?? [])
                  .map((s) {
                    final subId = s['id']?.toString() ?? '';
                    final subName = s['name']?.toString() ?? '';
                    final jobs = (s['JobMaster'] as List<dynamic>? ?? [])
                        .map((j) {
                          final jobMasterId = j['id']?.toString() ?? '';
                          // Prioritize jobNameId directly from the JobMaster entry
                          final jobNameId = j['id']?.toString() ?? '';
                          final targetJobId = jobNameId.isNotEmpty ? jobNameId : jobMasterId;

                          final jobNameObj = j['jobName'];
                          final nameCode = jobNameObj is Map ? jobNameObj['nameCode']?.toString() ?? '' : '';
                          final descriptions = jobNameObj is Map ? jobNameObj['descriptions']?.toString() ?? '' : '';
                          final jobCode = jobNameObj is Map ? jobNameObj['jobCode']?.toString() ?? '' : (j['jobCode']?.toString() ?? '');

                          // Build label: prefer nameCode, then build from descriptions + jobCode, then fallback
                          String label = nameCode;
                          if (label.isEmpty) {
                            if (descriptions.isNotEmpty && jobCode.isNotEmpty) {
                              label = '$descriptions ($jobCode)';
                            } else if (descriptions.isNotEmpty) {
                              label = descriptions;
                            } else {
                              label = jobCode;
                            }
                          }

                          if (targetJobId.isEmpty || label.isEmpty) return <String, dynamic>{};
                          return {
                            "id": targetJobId, // Storing jobName ID here
                            "jobMasterId": jobMasterId,
                            "label": label,
                            "jobName": nameCode,
                            "descriptions": j['descriptions']?.toString() ?? descriptions,
                            "jobType": j['jobType']?.toString() ?? '',
                            "jobLocation": j['jobLocation']?.toString() ?? '',
                            "sequence": j['sequence'] ?? 0,
                            "mandatory": j['mandatory'] ?? false,
                          };
                        })
                        .where((m) => (m['id'] ?? '').toString().isNotEmpty)
                        .toList();
                    return {"id": subId, "name": subName, "jobs": jobs};
                  })
                  .where(
                    (m) =>
                        (m['id'] as String).isNotEmpty &&
                        (m['name'] as String).isNotEmpty,
                  )
                  .toList();
              return {"id": id, "name": name, "subServices": subs};
            })
            .where(
              (m) =>
                  (m["id"] ?? '').toString().isNotEmpty &&
                  (m["name"] ?? '').toString().isNotEmpty,
            )
            .toList();
        serviceOptions.assignAll(mapped);
        services.assignAll(mapped.map((e) => e['name'] as String).toList());
        if (service.value != null && services.contains(service.value)) {
          final sel = mapped.firstWhereOrNull((m) => m['name'] == service.value);
          selectedServiceId.value = sel?['id']?.toString();
          final subs = (sel?['subServices'] as List<dynamic>? ?? [])
              .map((m) => m['name']?.toString() ?? '')
              .where((s) => s.isNotEmpty)
              .toList();
          subServices.assignAll(subs);
          subServiceDetailsByName
            ..clear()
            ..addAll(
              {
                for (final m in (sel?['subServices'] as List<dynamic>? ?? []))
                  (m['name']?.toString() ?? ''): Map<String, dynamic>.from(m),
              }..removeWhere((k, v) => k.isEmpty),
            );
          selectedSubServices.removeWhere((s) => !subServices.contains(s));
        } else {
          selectedServiceId.value = null;
          subServices.clear();
          selectedSubServices.clear();
          subServiceDetailsByName.clear();
        }
      }
    } finally {
      isLoadingService.value = false;
      update();
    }
  }

  void selectServiceByName(String? name) {
    if (name == null) {
      selectedServiceId.value = null;
      service.value = null;
      subServices.clear();
      selectedSubServices.clear();
      subServiceDetailsByName.clear();
      additionalServices.clear();
      update();
      return;
    }
    final found = serviceOptions.firstWhereOrNull((e) => e['name'] == name);
    selectedServiceId.value = found?['id']?.toString();
    service.value = name;
    final subs = (found?['subServices'] as List<dynamic>? ?? [])
        .map((m) => m['name']?.toString() ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
    subServices.assignAll(subs);
    selectedSubServices.clear();
    additionalServices.clear();
    subServiceDetailsByName
      ..clear()
      ..addAll(
        {
          for (final m in (found?['subServices'] as List<dynamic>? ?? []))
            (m['name']?.toString() ?? ''): Map<String, dynamic>.from(m),
        }..removeWhere((k, v) => k.isEmpty),
      );
    update();
  }

  void setSelectedSubServices(List<String> values) {
    final previous = selectedSubServices.toSet();
    final next = values.toSet();
    final toRemove = previous.difference(next);
    final toAdd = next.difference(previous);

    selectedSubServices.assignAll(values);

    if (toRemove.isNotEmpty) {
      additionalServices.removeWhere(
        (e) => toRemove.contains(e.subServiceName),
      );
    }

    if (toAdd.isNotEmpty) {
      final currentService = service.value ?? '';
      for (final subName in toAdd) {
        final detail = subServiceDetailsByName[subName];
        final subId = detail?['id']?.toString() ?? '';
        if (subId.isEmpty) continue;
        if (additionalServices.any((e) => e.subServiceId == subId)) continue;
        final jobsRaw = detail?['jobs'];
        final jobs = (jobsRaw is List)
            ? jobsRaw
                  .whereType<Map>()
                  .map((m) => Map<String, dynamic>.from(m))
                  .where(
                    (m) =>
                        (m['id'] ?? '').toString().isNotEmpty &&
                        (m['label'] ?? '').toString().isNotEmpty,
                  )
                  .toList()
            : <Map<String, dynamic>>[];
        additionalServices.add(
          AdditionalServiceEntry(
            serviceName: currentService,
            subServiceId: subId,
            subServiceName: subName,
            jobs: jobs,
          ),
        );
      }
    }
    update();
  }

  void removeSelectedSubService(String value) {
    final next = selectedSubServices.toList()..remove(value);
    setSelectedSubServices(next);
  }

  void addAdditionalService() {
    // Placeholder for future use; service must be selected first.
  }

  bool addAdditionalServiceBySubServiceName(String subServiceName) {
    final currentService = service.value ?? '';
    if (currentService.isEmpty) return false;
    final detail = subServiceDetailsByName[subServiceName];
    final subId = detail?['id']?.toString() ?? '';
    if (subId.isEmpty) return false;
    if (additionalServices.any((e) => e.subServiceId == subId)) return false;

    final jobsRaw = detail?['jobs'];
    final jobs = (jobsRaw is List)
        ? jobsRaw
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .where(
                (m) =>
                    (m['id'] ?? '').toString().isNotEmpty &&
                    (m['label'] ?? '').toString().isNotEmpty,
              )
              .toList()
        : <Map<String, dynamic>>[];

    additionalServices.add(
      AdditionalServiceEntry(
        serviceName: currentService,
        subServiceId: subId,
        subServiceName: subServiceName,
        jobs: jobs,
      ),
    );
    if (!selectedSubServices.contains(subServiceName)) {
      selectedSubServices.add(subServiceName);
    }
    update();
    return true;
  }

  void removeAdditionalService(int index) {
    if (index >= 0 && index < additionalServices.length) {
      final subName = additionalServices[index].subServiceName;
      additionalServices.removeAt(index);
      selectedSubServices.remove(subName);
    }
  }

  void removeAdditionalServiceBySubServiceName(String subServiceName) {
    additionalServices.removeWhere((e) => e.subServiceName == subServiceName);
  }

  // ── Risk cover ────────────────────────────────────────────────────────────

  Future<void> fetchRiskCovers() async {
    try {
      isLoadingRiskCover.value = true;
      final uri = Endpoints.searchGeneralCode();
      final body = {
        "sortBy": "codeValue",
        "sortOrder": "asc",
        "filters": {"codeType": "RiskCover"},
      };
      final response = await _apiService.postJson(uri, body);
      if (response != null && response['data'] != null) {
        final List<dynamic> list = response['data']['data'] ?? [];
        final mapped = list
            .map(
              (e) => LookupEntry(
                id: e['id']?.toString() ?? '',
                value: e['codeValue']?.toString() ?? '',
              ),
            )
            .where((e) => e.id.isNotEmpty && e.value.isNotEmpty)
            .toList();
        if (mapped.isNotEmpty) {
          riskCoverOptions.assignAll(mapped);
          riskCovers.assignAll(mapped.map((e) => e.value).toList());
          if (riskCover.value != null) selectRiskCoverByValue(riskCover.value);
        }
      }
    } finally {
      isLoadingRiskCover.value = false;
      update();
    }
  }

  void selectRiskCoverByValue(String? value) {
    if (value == null) {
      riskCover.value = null;
      selectedRiskCoverId.value = null;
      update();
      return;
    }
    riskCover.value = value;
    final found = riskCoverOptions.firstWhereOrNull((e) => e.value == value);
    selectedRiskCoverId.value = found?.id;
    update();
  }

  // ── Load weight UOMs ──────────────────────────────────────────────────────

  Future<void> fetchLoadWeightUoms() async {
    try {
      isLoadingLoadWeightUoms.value = true;
      final uri = Endpoints.searchUom();
      final body = CNManagementFilter.fetchLoadWeightUoms;
      final response = await _apiService.postJson(uri, body);
      final List<dynamic> list =
          (response?['data']?['data'] as List<dynamic>?) ?? [];
      final seen = <String>{};
      final options = <String>[];
      for (final item in list) {
        final raw = (item as Map?)?['options'];
        if (raw is List) {
          for (final opt in raw) {
            final s = opt?.toString().trim();
            if (s != null && s.isNotEmpty && !seen.contains(s)) {
              seen.add(s);
              options.add(s);
            }
          }
        }
      }
      if (options.isNotEmpty) {
        loadWeightUoms.assignAll(options);
        if (loadWeightUom.value == null || !loadWeightUoms.contains(loadWeightUom.value)) {
          final matched = options.firstWhereOrNull(
            (e) => e.toUpperCase() == 'KG' || e.toLowerCase().contains('kg') || e.toLowerCase().contains('kilogram')
          );
          if (matched != null) {
            loadWeightUom.value = matched;
          } else {
            loadWeightUom.value = null;
          }
        }
      } else {
        loadWeightUoms.assignAll(['KG', 'Ton']);
      }
    } catch (e) {
      if (loadWeightUoms.isEmpty) {
        loadWeightUoms.assignAll(['KG', 'Ton']);
      }
    } finally {
      isLoadingLoadWeightUoms.value = false;
      update();
    }
  }

  // ── BR status ─────────────────────────────────────────────────────────────

  Future<void> fetchBrStatuses() async {
    if (isLoadingBrStatus.value) return;
    try {
      isLoadingBrStatus.value = true;
      final uri = Endpoints.searchGeneralCode();
      final codeTypes = ['BRStatus', 'BRSTATUS', 'BrStatus', 'BR_STATUS'];
      for (final codeType in codeTypes) {
        final body = {
          "page": 1,
          "limit": 50,
          "sortBy": "codeValue",
          "sortOrder": "asc",
          "filters": {
            "codeType": {"equals": codeType},
          },
        };
        final response = await _apiService.postJson(uri, body);
        if (response == null || response['data'] == null) continue;
        final List<dynamic> list = response['data']['data'] ?? [];
        final mapped = list
            .map(
              (e) => LookupEntry(
                id: e['id']?.toString() ?? '',
                value: e['codeValue']?.toString() ?? '',
              ),
            )
            .where((e) => e.id.isNotEmpty && e.value.isNotEmpty)
            .toList();
        if (mapped.isEmpty) continue;
        brStatusOptions.assignAll(mapped);
        brStatuses.assignAll(mapped.map((e) => e.value).toList());
        final preferred = mapped.firstWhereOrNull((m) {
          final v = m.value.toLowerCase();
          return v == 'created' || v == 'draft' || v == 'new' || v == 'open';
        });
        selectedBrStatusId.value = preferred?.id ?? mapped.first.id;
        update();
        return;
      }
    } finally {
      isLoadingBrStatus.value = false;
      update();
    }
  }
  // ── Service Network ───────────────────────────────────────────────────────
  final isFetchingServiceNetwork = false.obs;
  final serviceNetworkResponse = Rxn<Map<String, dynamic>>();
  String? _lastFetchedKey;

  Future<void> checkAndFetchServiceNetwork() async {
    final consignorId = selectedConsignorId.value;
    final consigneeId = selectedConsigneeId.value;
    final serviceId = selectedServiceId.value;

    final transportSubServiceIds = selectedSubServices
        .map((name) => subServiceDetailsByName[name]?['id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();

    if (consignorId == null || consignorId.isEmpty ||
        consigneeId == null || consigneeId.isEmpty ||
        serviceId == null || serviceId.isEmpty ||
        transportSubServiceIds.isEmpty) {
      serviceNetworkResponse.value = null;
      _lastFetchedKey = null;
      return;
    }

    // Sort sub-services to make the key order-independent
    final sortedSubServices = List<String>.from(transportSubServiceIds)..sort();
    final key = '$consignorId|$consigneeId|$serviceId|${sortedSubServices.join(",")}';
    if (key == _lastFetchedKey) {
      return;
    }
    _lastFetchedKey = key;

    try {
      isFetchingServiceNetwork.value = true;
      final uri = Endpoints.searchServiceNetwork();
      final body = {
        "filters": {
          "serviceId": serviceId,
          "subServiceId": {
            "in": transportSubServiceIds,
          },
          "consignorId": consignorId,
          "consigneeId": consigneeId,
          "network": {
            "some": {}
          },
        },
        "include": {
          "serviceType": {
            "include": {
              "serviceName": true,
            },
          },
          "subServiceType": {
            "include": {
              "JobMaster": {
                "include": {
                  "TaskMaster": {
                    "include": {
                      "taskActions": true,
                      "taskInstructions": true,
                    },
                  },
                  "jobName": true,
                },
              },
            },
          },
          "network": true,
        },
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['status'] == 'success') {
        final data = response['data'];
        if (data is Map) {
          final list = data['data'];
          if (list is! List || list.isEmpty) {
            SnackbarHelper.showWarning(
              'No service network found for the selected route and service.',
              title: 'No Service Network Data',
            );
          }
          if (list is List && list.isNotEmpty) {
            serviceNetworkResponse.value = Map<String, dynamic>.from(list.first as Map);
            recalculateEddAndRdd();
            return;
          }
        }
      }
      serviceNetworkResponse.value = null;
    } catch (e) {
      log('Error fetching service network: $e');
      SnackbarHelper.showError(
        'Failed to fetch service network: $e',
        title: 'Service Network Error',
      );
      serviceNetworkResponse.value = null;
    } finally {
      isFetchingServiceNetwork.value = false;
      update();
    }
  }

  Future<void> fetchBillingParties({required String customerId}) async {
    try {
      isLoadingBillingParty.value = true;
      final uri = Endpoints.searchBillingParty();
      final body = {
        "page": 1,
        "limit": 100,
        "sortBy": "nameCode",
        "sortOrder": "asc",
        "filters": {"customerId": customerId},
        "select": {"nameCode": true, "id": true, "name": true}
      };
      final response = await _apiService.postJson(uri, body);
      List<dynamic> list = [];
      if (response != null && response['data'] != null) {
        list = response['data']['data'] ?? [];
      }
      final mapped = list.map((e) {
        return NamedOption(
          id: e['id']?.toString() ?? '',
          name: e['nameCode']?.toString() ?? e['name']?.toString() ?? '',
        );
      }).toList();
      billingPartyOptions.assignAll(mapped);
      billingParties.assignAll(mapped.map((e) => e.name).toList());

      // Do not auto-select billing party on load
      selectedBillingPartyId.value = null;
      billingParty.value = null;
    } catch (e) {
      debugPrint('Error loading billing parties: $e');
    } finally {
      isLoadingBillingParty.value = false;
      update();
    }
  }

  void recalculateEddAndRdd() {
    final net = serviceNetworkResponse.value;
    if (net == null) return;

    final networkList = net['network'] as List? ?? [];
    final int daysFromItems = networkList.length;

    double sumOfTransitTime = 0.0;
    for (final item in networkList) {
      if (item is Map) {
        final transit = item['transitTime'];
        if (transit != null) {
          sumOfTransitTime += double.tryParse(transit.toString()) ?? 0.0;
        }
      }
    }

    int daysFromTransit = 0;
    if (sumOfTransitTime >= 24) {
      daysFromTransit = 1;
    }

    final int totalDaysToAdd = daysFromItems + daysFromTransit;
    final baseDate = pickupDate.value;
    final calculatedDate = baseDate.add(Duration(days: totalDaysToAdd));

    eddDate.value = calculatedDate;
    rddDate.value = calculatedDate;
    update();
  }
}
