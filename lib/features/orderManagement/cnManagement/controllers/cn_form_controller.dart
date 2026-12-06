import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:intl/intl.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/enums/form_type.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:http_parser/http_parser.dart';
import 'package:transportation/core/utils/id_utils.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/features/orderManagement/cnManagement/controllers/article_controller.dart';
import 'package:transportation/features/orderManagement/cnManagement/filter/cn_filter.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/article_model.dart';
import 'package:transportation/features/orderManagement/cnManagement/controllers/cn_details_controller.dart';
import 'package:transportation/features/orderManagement/bookingRequest/controllers/booking_request_controller.dart';


import '../models/booking_job_entry.dart';
import '../models/gc_payload.dart';
import 'cn_form_utils.dart';
import 'mixins/cn_basic_info_mixin.dart';
import 'mixins/cn_charges_mixin.dart';
import 'mixins/cn_documents_mixin.dart';
import 'mixins/cn_execution_plan_mixin.dart';
import 'mixins/cn_goods_info_mixin.dart';
import 'mixins/cn_instructions_mixin.dart';
import 'mixins/cn_invoice_mixin.dart';


class CnFormController extends GetxController
    with
        CnBasicInfoMixin,
        CnGoodsInfoMixin,
        CnChargesMixin,
        CnInstructionsMixin,
        CnInvoiceMixin,
        CnDocumentsMixin,
        CnExecutionPlanMixin {
  final String? tag;
  CnFormController({this.tag});

  final ApiService _apiService = Get.find<ApiService>();
  Timer? _contractRateTimer;
  String? _lastFetchedContractRateKey;

  void clearContractRateCacheKey() {
    _lastFetchedContractRateKey = null;
  }

  final formKey = GlobalKey<FormState>();
  final currentStep = 0.obs;
  final PageController pageController = PageController();

  final isEditMode = false.obs;
  final editingGcId = RxnString();
  final editingGcNumber = RxnString();
  final isLoadingEdit = false.obs;
  final isSubmitting = false.obs;
  final isSaving = false.obs;
  final editingGcStatusId = RxnString();
  final bookingStatus = ''.obs;
  bool get isConfirmed {
    final s = bookingStatus.value.trim().toLowerCase();
    return s == 'confirmed' || s == 'delivered' || s == 'completed';
  }
  final originalBookingJobs = <Map<String, dynamic>>[];
  final isLoadingBootstrap = true.obs;
  bool _isBootstrapping = false;

  bool validateBasicInfo() {
    if (selectedCustomerId.value == null || selectedCustomerId.value!.isEmpty) {
      showCommonDialog(
        title: 'Required Field',
        message: 'Customer selection is required.',
        isError: true,
      );
      return false;
    }
    if (formType.value == FormType.cn) {
      if (cnType.value == null || cnType.value!.isEmpty) {
        showCommonDialog(
          title: 'Required Field',
          message: 'CN Type selection is required.',
          isError: true,
        );
        return false;
      }
      if (selectedBillingPartyId.value == null || selectedBillingPartyId.value!.isEmpty) {
        showCommonDialog(
          title: 'Required Field',
          message: 'Billing Party selection is required.',
          isError: true,
        );
        return false;
      }
      if (cnDate.value == null) {
        showCommonDialog(
          title: 'Required Field',
          message: 'CN Date is required.',
          isError: true,
        );
        return false;
      }
    }
    if (selectedConsignorId.value == null || selectedConsignorId.value!.isEmpty) {
      showCommonDialog(
        title: 'Required Field',
        message: 'Consignor selection is required.',
        isError: true,
      );
      return false;
    }
    if (selectedConsigneeId.value == null || selectedConsigneeId.value!.isEmpty) {
      showCommonDialog(
        title: 'Required Field',
        message: 'Consignee selection is required.',
        isError: true,
      );
      return false;
    }
    if (selectedConsignorId.value != null && selectedConsignorId.value == selectedConsigneeId.value) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Consignor and Consignee cannot be the same.',
        isError: true,
      );
      return false;
    }
    if (service.value == null || service.value!.isEmpty) {
      showCommonDialog(
        title: 'Required Field',
        message: 'Service selection is required.',
        isError: true,
      );
      return false;
    }
    if (riskCover.value == null || riskCover.value!.isEmpty) {
      showCommonDialog(
        title: 'Required Field',
        message: 'Risk Cover selection is required.',
        isError: true,
      );
      return false;
    }
    if (pickupDate.value == null) {
      showCommonDialog(
        title: 'Required Field',
        message: 'PickUp Date is required.',
        isError: true,
      );
      return false;
    }
    return true;
  }

  void goToStep(int step) {
    if (currentStep.value == 0 && step > 0) {
      if (!(formKey.currentState?.validate() ?? false)) {
        return; // Validation failed, block navigation
      }
      if (!validateBasicInfo()) {
        return; // Validation failed, block navigation
      }
    }
    currentStep.value = step;
    if (pageController.hasClients) {
      pageController.animateToPage(
        step,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void goToPreviousStep() {
    if (currentStep.value > 0) {
      goToStep(currentStep.value - 1);
    }
  }

  void goToNextStep() {
    goToStep(currentStep.value + 1);
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    initChargeListeners();
    initExecutionPlanListeners();

    void onServiceNetworkTrigger(dynamic _) {
      if (!isLoadingEdit.value && !isLoadingBootstrap.value) {
        checkAndFetchServiceNetwork();
      }
    }

    ever(selectedConsignorId, onServiceNetworkTrigger);
    ever(selectedConsigneeId, onServiceNetworkTrigger);
    ever(selectedServiceId, onServiceNetworkTrigger);
    ever(selectedSubServices, onServiceNetworkTrigger);

    // Auto-fetch contract rates listeners
    ever(selectedCustomerId, (_) => checkAndFetchContractRate(triggeredByShipments: false));
    ever(consignor, (_) => checkAndFetchContractRate(triggeredByShipments: false));
    ever(consignee, (_) => checkAndFetchContractRate(triggeredByShipments: false));
    ever(service, (_) => checkAndFetchContractRate(triggeredByShipments: false));
    ever(selectedSubServices, (_) => checkAndFetchContractRate(triggeredByShipments: false));
    ever(pickupDate, (_) => checkAndFetchContractRate(triggeredByShipments: false));
    ever(loadWeightUom, (_) => checkAndFetchContractRate(triggeredByShipments: false));
    ever(serviceNetworkResponse, (_) => checkAndFetchContractRate(triggeredByShipments: false));
    ever(shipments, (_) => checkAndFetchContractRate(triggeredByShipments: true));
    ever(selectedVehicleTypeId, (_) => checkAndFetchContractRate(triggeredByShipments: false));
    loadWeightController.addListener(_debounceContractRateCall);
  }

  Future<void> bootstrap({String? createFromBookingId}) async {
    if (_isBootstrapping) return;
    _isBootstrapping = true;
    try {
      isLoadingBootstrap.value = true;
      resetFormState();
      final args = Get.arguments;
      final selectedType = (args is Map ? args['formType'] as FormType? : null) ?? formType.value;
      initFormTypeControllers(selectedType);

      final isBooking = formType.value == FormType.bookingRequest;
      // Only register ArticleController in Booking Request mode (not used in CN mode)
      if (isBooking && !Get.isRegistered<ArticleController>()) {
        Get.put(ArticleController());
      }

      final isEditArg = args is Map && args['mode'] == 'edit';
      final editId = isEditArg ? (args['id']?.toString() ?? '') : '';
      if (isEditArg && editId.isNotEmpty) {
        isEditMode.value = true;
      }

      await loadSelectedBranch();

      // Defer Add-modal-only lookups to background so they don't block initial form render
      unawaited(fetchInstructionLookups());
      unawaited(fetchTransactionDocuments());

      Map<String, dynamic>? prefetchedEditData;
      bool prefetchedEditAttempted = false;
      bool customerLookupsPreloaded = false;
      bool parentAttachmentsChecked = false;

      // Essential lookups needed before restoring form fields/lists
      final essentialLookupsFuture = Future.wait([
        if (!isBooking) fetchCnTypes(),
        fetchCustomers(),
        fetchRiskCovers(),
        fetchBrStatuses(),
        fetchServices(),
        fetchLoadWeightUoms(),
        fetchVehicleTypes(),
        fetchChargeLookups(),
        fetchMaterialList(),
        fetchGhuList(),
      ]);

      // In edit mode, fetch record details + customer-dependent lookups in parallel with essential lookups
      Future<void> prefetchEditFuture() async {
        if (!isEditArg || editId.isEmpty) return;
        prefetchedEditAttempted = true;
        final data = await _fetchGcDetails(editId);
        if (data == null) return;
        prefetchedEditData = data;

        final customerId = data['customerId']?.toString() ?? '';
        final bookingId = data['bookingId']?.toString() ?? '';
        final needsParentAttachments = !isBooking &&
            (data['attachments'] == null || (data['attachments'] as List).isEmpty) &&
            bookingId.isNotEmpty;

        await Future.wait([
          if (customerId.isNotEmpty) ...[
            fetchContracts(customerId: customerId),
            fetchConsignors(customerId: customerId),
            if (!isBooking) fetchBookingList(customerId: customerId),
            fetchBillingParties(customerId: customerId),
          ],
          if (needsParentAttachments)
            _fetchParentBookingAttachmentsInto(bookingId, editId, data),
        ]);

        if (customerId.isNotEmpty) {
          customerLookupsPreloaded = true;
        }
        parentAttachmentsChecked = true;
      }

      await Future.wait([
        essentialLookupsFuture,
        prefetchEditFuture(),
      ]);
      rebuildExecutionPlanRows();

      if (args is Map && args['mode'] == 'createFromBooking') {
        final bId = args['bookingId']?.toString() ?? createFromBookingId ?? '';
        if (bId.isNotEmpty) {
          await initFromBookingForCn(bId);
        }
      } else if (createFromBookingId != null && createFromBookingId.isNotEmpty) {
        await initFromBookingForCn(createFromBookingId);
      } else if (isEditArg && editId.isNotEmpty) {
        await loadGcForEdit(
          editId,
          prefetchedData: prefetchedEditData,
          prefetchedAttempted: prefetchedEditAttempted,
          customerLookupsPreloaded: customerLookupsPreloaded,
          parentAttachmentsChecked: parentAttachmentsChecked,
        );
      }
    } catch (e) {
      debugPrint('Error bootstrapping CN Form: $e');
    } finally {
      _isBootstrapping = false;
      isLoadingBootstrap.value = false;
    }
  }

  @override
  void onClose() {
    // disposeFormTypeControllers();
    // consignorAddressController.dispose();
    // consigneeAddressController.dispose();
    // remarksController.dispose();
    // riskCoverAmountController.dispose();
    // loadWeightController.dispose();
    // ghuDescriptionController.dispose();
    // ghuQtyController.dispose();
    // weightController.dispose();
    // ghuSerialNoController.dispose();
    // goodsValueController.dispose();
    // hsnCodeController.dispose();
    // lengthController.dispose();
    // widthController.dispose();
    // heightController.dispose();
    // chargeRateController.dispose();
    // chargeValueController.dispose();
    // taxValueController.dispose();
    // instructionDescriptionController.dispose();
    // invoiceNumberController.dispose();
    // invoiceValueController.dispose();
    // eWaybillController.dispose();
    // documentNumberController.dispose();
    // documentDescriptionController.dispose();
    // jobNameController.dispose();
    // jobInstructionController.dispose();
    // jobDescriptionController.dispose();
    // jobSequenceController.dispose();

    loadWeightController.removeListener(_debounceContractRateCall);
    _contractRateTimer?.cancel();
    pageController.dispose();
    super.onClose();
  }

  // ── Submit / Save ─────────────────────────────────────────────────────────

  Future<void> onSave() async {
    if (isSaving.value) return;
    try {
      isSaving.value = true;
      update();
      await submitGc(submit: false);
    } finally {
      isSaving.value = false;
      update();
    }
  }

  Future<void> onSubmit() async {
    if (formKey.currentState != null) {
      if (!formKey.currentState!.validate()) return;
    }
    if (!validateBasicInfo()) {
      return;
    }
    await submitGc(submit: true);
  }

  Future<void> submitGc({required bool submit}) async {
    if (isSubmitting.value) return;
    try {
      if (editingShipmentIndex.value != null) {
        addShipment();
      }
      isSubmitting.value = true;
      update();
      final payload = await _buildGcPayload(submit: submit);
      final editId = editingGcId.value;
      final isEdit = isEditMode.value && editId != null && editId.isNotEmpty;

      // Conditional Endpoint Routing
      final isBooking = formType.value == FormType.bookingRequest;
      final uri = isBooking
          ? (isEdit ? Endpoints.updateBooking(editId) : Endpoints.addBooking())
          : (isEdit ? Endpoints.updateGc(editId) : Endpoints.addGc());

      // 1. Prepare files and filesMeta from the documents list in CnDocumentsMixin
      final uploadFiles = <MultipartFilePath>[];
      final filesMetaList = <Map<String, dynamic>>[];

      for (final doc in documents) {
        final docTypeId = doc['transactionDocumentId']?.toString() ?? '';
        final docNo = doc['documentNumber']?.toString() ?? '';
        final desc = doc['description']?.toString() ?? '';
        final rawFiles = doc['files'];

        if (rawFiles is List) {
          for (final f in rawFiles) {
            if (f is Map) {
              final path = f['path']?.toString() ?? '';
              final name = f['name']?.toString() ?? '';
              final size = f['size'] as num? ?? 0;

              // Only upload local files (i.e. those that are not remote URLs)
              if (path.isNotEmpty && !path.startsWith('http')) {
                final uniqueId = IdUtils.generateUuid();
                final ext = name.split('.').last.toLowerCase();
                MediaType? mediaType;
                String mimeType = 'application/octet-stream';
                if (ext == 'jpg' || ext == 'jpeg') {
                  mediaType = MediaType('image', 'jpeg');
                  mimeType = 'image/jpeg';
                } else if (ext == 'png') {
                  mediaType = MediaType('image', 'png');
                  mimeType = 'image/png';
                } else if (ext == 'pdf') {
                  mediaType = MediaType('application', 'pdf');
                  mimeType = 'application/pdf';
                }
                final filenameWithPrefix = '${uniqueId}_$name';
                uploadFiles.add(
                  MultipartFilePath(
                    field: 'files', // Key expected by backend for binary file parts
                    path: path,
                    filename: filenameWithPrefix,
                    contentType: mediaType,
                  ),
                );

                filesMetaList.add({
                  'documentNumber': docNo,
                  'documentType': docTypeId,
                  'description': desc,
                  'id': uniqueId,
                  'uniqueId': uniqueId,
                  'name': name,
                  'size': size,
                  'type': mimeType,
                });
              }
            }
          }
        }
      }

      // Build filesInfo for edit mode (retained vs deleted files)
      final filesInfo = <String, dynamic>{
        'deleted': documentsToDelete.toList(),
        'retained': documents
            .where((doc) {
          final id = doc['id']?.toString() ?? '';
          return id.isNotEmpty && id.length > 15 && !documentsToDelete.contains(id);
        })
            .map((doc) => {
          'id': doc['id'],
          'documentNumber': doc['documentNumber'],
          'documentType': doc['transactionDocumentId'] ?? doc['transactionDocument'],
          'description': doc['description'],
        })
            .toList(),
      };

      // 2. Put metadata lists into form fields
      final fields = <String, String>{
        'data': jsonEncode(payload),
        if (filesMetaList.isNotEmpty) 'filesMeta': jsonEncode(filesMetaList),
        if (isEdit)
          'filesInfo': jsonEncode({
            'deleted': filesInfo['deleted'],
            'retained': buildRetainedFilesList(),
          }),
      };

      // 3. Make multipart request passing fields and binary files
      final response = await (isEdit
          ? _apiService.putMultipartFromPaths(
        uri,
        fields: fields,
        files: uploadFiles.isEmpty ? null : uploadFiles,
      )
          : _apiService.postMultipartFromPaths(
        uri,
        fields: fields,
        files: uploadFiles.isEmpty ? null : uploadFiles,
      ));

      final ok = response is Map && (response['status'] == 'success');
      final message =
          (response is Map ? response['message'] : null)?.toString() ??
              (ok ? 'Submitted' : 'Failed');

      if (ok) {
        if (true) {
          Get.back();
          if (Get.isRegistered<CnDetailsController>()) {
            Get.find<CnDetailsController>().fetchGcList();
          }
          if (Get.isRegistered<BookingRequestController>()) {
            Get.find<BookingRequestController>().fetchBookingList();
          }
        }
        SnackbarHelper.showSuccess(message);
      } else {
        SnackbarHelper.showError(message);
      }
    } catch (e) {
      SnackbarHelper.showError(e.toString());
    } finally {
      isSubmitting.value = false;
      update();
    }
  }

  Future<Map<String, dynamic>> _buildGcPayload({required bool submit}) async {
    // Sync articles from ArticleController if it is active
    if (Get.isRegistered<ArticleController>()) {
      final ac = Get.find<ArticleController>();
      setArticles(ac.selectedArticles.toList());
    }

    final selectedBranchId =
        bookingBranchId.value ?? await StorageHelper.getSelectedBranchId();
    if (selectedBranchId != null && selectedBranchId.isNotEmpty) {
      bookingBranchId.value = selectedBranchId;
    }

    final customerRow = customerOptions.firstWhereOrNull(
      (e) => e.id == selectedCustomerId.value,
    );
    final consignorRow = consignorOptions.firstWhereOrNull(
      (e) => e.id == selectedConsignorId.value,
    );
    final consigneeRow = consignorOptions.firstWhereOrNull(
      (e) => e.id == selectedConsigneeId.value,
    );

    final transportSubServiceIds = selectedSubServices
        .map((name) => subServiceDetailsByName[name]?['id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();

    final servingBranchIdResolved =
        servingBranchId.value ?? branchIdByName[servingBranch.value ?? ''];
    final deliveryBranchIdResolved =
        deliveryBranchId.value ?? branchIdByName[deliveryBranch.value ?? ''];

    final serviceNetwork = serviceNetworkResponse.value;
    final bookingServices = additionalServices
        .map(
          (e) {
        List<String> jobIds = [];

        // 1. Try to extract jobName IDs from JobMaster inside serviceNetworkResponse for this subService
        if (serviceNetwork != null) {
          final subServiceType = serviceNetwork['subServiceType'];
          if (subServiceType is Map && subServiceType['id'] == e.subServiceId) {
            final jobMaster = subServiceType['JobMaster'];
            if (jobMaster is List) {
              jobIds = jobMaster
                  .map((j) {
                // Prioritize jobNameId directly from the JobMaster entry
                final jobNameId = j['id']?.toString() ?? '';
                if (jobNameId.isNotEmpty) {
                  return jobNameId;
                }
                // Fallback directly to object's id
                return j['id']?.toString() ?? '';
              })
                  .where((id) => id.isNotEmpty)
                  .toList();
            }
          }
        }

        // 2. Fallback to locally loaded jobs if service network lookup didn't find anything
        if (jobIds.isEmpty) {
          jobIds = e.jobs
              .map((m) => m['id']?.toString() ?? '')
              .where((id) => id.isNotEmpty)
              .toList();
        }

        return {
          "serviceId": selectedServiceId.value ?? '',
          "subServiceId": e.subServiceId,
          "bookingServiceJob": jobIds,
          "isReadOnly": true,
          "startDate": dateOnlyUtcIso(e.startDate.value ?? cnDate.value),
          "endDate": dateOnlyUtcIso(e.endDate.value ?? pickupDate.value),
        };
      },
    )
        .toList();

    final totalPkgs = shipments.fold<num>(0, (sum, s) => sum + numOrZero(s['quantity'])) +
        articles.fold<num>(0, (sum, a) => sum + a.quantity);
    final totalWt = totalWeightInTons;
    final totalVol = totalVolumeCft;
    final totalDist = serviceNetworkResponse.value?['totalDistance'] as num?;

    final bookingJobsList = <Map<String, dynamic>>[];
    if (originalBookingJobs.isNotEmpty) {
      for (final job in originalBookingJobs) {
        final jobMap = Map<String, dynamic>.from(job);
        jobMap['totalPackages'] = totalPkgs;
        jobMap['totalWeight'] = totalWt;
        jobMap['totalVolume'] = totalVol;
        jobMap['sequence'] = bookingJobsList.length + 1;
        if (totalDist != null) {
          jobMap['totalDistance'] = totalDist;
        }
        if (jobMap['startDate'] != null) {
          final dt = parseServerDateTime(jobMap['startDate']);
          if (dt != null) jobMap['startDate'] = dateTimeUtcIso(dt);
        }
        if (jobMap['endDate'] != null) {
          final dt = parseServerDateTime(jobMap['endDate']);
          if (dt != null) jobMap['endDate'] = dateTimeUtcIso(dt);
        }
        final rawTasks = jobMap['bookingTask'];
        if (rawTasks is List) {
          jobMap['bookingTask'] = rawTasks.map((t) {
            if (t is! Map) return t;
            final tMap = Map<String, dynamic>.from(t);
            final taskId = tMap['id']?.toString() ?? '';
            final rawActions = tMap['taskActions'];
            if (rawActions is List) {
              tMap['taskActions'] = rawActions.map((act) {
                if (act is! Map) return act;
                final actMap = Map<String, dynamic>.from(act);
                if (taskId.isNotEmpty) {
                  actMap['taskId'] = taskId;
                }
                return actMap;
              }).toList();
            }
            final rawInst = tMap['taskInstructions'];
            if (rawInst is List) {
              tMap['taskInstructions'] = rawInst.map((inst) {
                if (inst is! Map) return inst;
                final instMap = Map<String, dynamic>.from(inst);
                if (taskId.isNotEmpty) {
                  instMap['taskId'] = taskId;
                }
                return instMap;
              }).toList();
            }
            return tMap;
          }).toList();
        }
        bookingJobsList.add(jobMap);
      }
    } else if (serviceNetworkResponse.value != null) {
      bookingJobsList.addAll(buildBookingJobsFromServiceNetwork(
        serviceNetworkResponse.value!,
        consignor.value ?? '',
        consignee.value ?? '',
      ));
    } else {
      int jobIndex = 0;
      for (final entry in additionalServices) {
        for (final job in entry.jobs) {
          bookingJobsList.add(BookingJobEntry(
            id: jobIndex,
            serviceName: entry.serviceName,
            subServiceName: entry.subServiceName,
            descriptions: job['descriptions']?.toString() ?? '',
            jobName: job['jobName']?.toString() ?? '',
            jobType: normaliseJobType(job['jobType']?.toString()),
            jobLocation: job['jobLocation']?.toString() ?? '',
            sequence: (job['sequence'] as int?) ?? jobIndex + 1,
            mandatory: (job['mandatory'] as bool?) ?? false,
          ).toMap());
          jobIndex++;
        }
      }
      for (final row in userAddedExecutionJobs) {
        bookingJobsList.add(BookingJobEntry(
          id: jobIndex,
          serviceName: row['serviceName']?.toString() ?? '',
          subServiceName: row['subServiceName']?.toString() ?? '',
          descriptions: row['descriptions']?.toString() ?? '',
          jobName: row['jobName']?.toString() ?? '',
          jobType: normaliseJobType(row['jobType']?.toString()),
          jobLocation: row['jobLocation']?.toString() ?? '',
          sequence: (row['sequence'] as int?) ?? jobIndex + 1,
          mandatory: (row['mandatory'] as bool?) ?? false,
          instruction: row['instruction']?.toString() ?? '',
        ).toMap());
        jobIndex++;
      }
    }

    final plainName = customerRow?.plainName.trim() ?? '';
    final customerPlainName =
        plainName.isNotEmpty ? plainName : customer.value ?? '';

    final isBooking = formType.value == FormType.bookingRequest;

    final formattedCharges = charges.map((c) {
      final typeId = c['chargeTypeId']?.toString() ?? '';
      final servicesIncluded = List<String>.from(c['servicesIncluded'] ?? []);
      final includingCharge = servicesIncluded.where((id) => id != typeId).toList();
      final chargeableVal = c['chargeable']?.toString() ?? '';
      final isChargeable = chargeableVal.toLowerCase() == 'yes' || c['chargeable'] == true;

      final List<String> incChargeNames = List<String>.from(c['servicesIncludedNames'] ?? []);
      final List<Map<String, String>> incChargeDetails = [];
      for (int idx = 0; idx < includingCharge.length; idx++) {
        final id = includingCharge[idx];
        final name = idx < incChargeNames.length ? incChargeNames[idx] : '';
        incChargeDetails.add({
          'chargeTypeId': id,
          'chargeTypeName': name,
        });
      }

      final includingChargeLabelStr = incChargeNames.join(', ');

      return {
        if (c['id'] != null) 'id': c['id'],
        if (!isBooking && c['gcId'] != null) 'gcId': c['gcId'],
        if (c['includingChargeList'] != null)
          'includingChargeList': c['includingChargeList']
        else
          'includingChargeDetails': incChargeDetails,
        'chargeTypeId': typeId,
        'chargeName': c['chargeName']?.toString() ?? '',
        'chargeRate': parseNum(c['chargeRate']?.toString() ?? '0') ?? 0,
        'chargeable': isChargeable,
        'rateBasisCode': c['rateBasisId']?.toString() ?? '',
        'rateBasisName': c['rateBasis']?.toString() ?? '',
        'includingCharge': includingCharge,
        'includingChargeLabel': includingChargeLabelStr,
        'isAutoPopulated': c['isSystem'] == true || c['isAutoPopulated'] == true,
        'chargeValue': parseNum(c['chargeValue']?.toString() ?? '0') ?? 0,
        'taxRate': parseNum(c['taxRate']?.toString() ?? '0') ?? 0,
        'taxValue': parseNum(c['taxValue']?.toString() ?? '0') ?? 0,
        'totalAmount': parseNum(c['totalAmount']?.toString() ?? '0') ?? 0,
      };
    }).toList();

    return GcPayload(
      // Common Fields
      customerId: selectedCustomerId.value ?? '',
      customerCode: customerCode.value ?? customerRow?.code ?? '',
      customerName: customerPlainName,
      customerContractId: selectedContractId.value,
      vehicleTypeId: selectedVehicleTypeId.value,
      billingPartyId: selectedBillingPartyId.value,
      billingPartyName: billingParty.value,

      // Add these two fields (Common):
      transportServiceTypeId: selectedServiceId.value ?? '',
      transportSubService: transportSubServiceIds,

      consignorId: selectedConsignorId.value ?? '',
      consignorName: consignor.value ?? '',

      // Add this field (Common):
      consignorCode: consignorRow?.code ?? '',

      consignorAddress: sanitizeInput(consignorAddressController.text),
      consigneeId: selectedConsigneeId.value ?? '',
      consigneeName: consignee.value ?? '',
      consigneeAddress: sanitizeInput(consigneeAddressController.text),
      consigneeCode: consigneeRow?.code ?? '',
      consigneeEmail: consigneeRow?.email ?? '',
      consigneeMobile: consigneeRow?.mobile ?? '',
      bookingBranchId: bookingBranchId.value ?? selectedBranchId,
      servingBranchId: servingBranchIdResolved,
      deliveryBranchId: deliveryBranchIdResolved,
      pickupDateTime: dateTimeUtcIso(pickupDate.value),
      edd: eddDate.value != null ? dateOnlyUtcIso(eddDate.value!) : null,
      rdd: rddDate.value != null ? dateOnlyUtcIso(rddDate.value!) : null,
      dropByConsignor: dropByConsignor.value,
      pickupByConsignee: consigneePickup.value,
      loadWeight: parseNum(loadWeightController.text),
      loadWeightUom: loadWeightUom.value,
      riskCoverId: selectedRiskCoverId.value,
      riskCoverAmount: parseNum(riskCoverAmountController.text),
      remarks: sanitizeInput(remarksController.text),
      bookingService: bookingServices,
      charges: formattedCharges,
      articles: isBooking ? (buildArticlesPayload()['articles'] as List<dynamic>) : [],
      instructions: instructions.map((i) {
        var name = i['plainName']?.toString() ?? i['instructionName']?.toString() ?? '';
        // Fallback: Strip suffix e.g., "Handling (INST003)" -> "Handling"
        if (name.contains(' (') && name.endsWith(')')) {
          name = name.substring(0, name.lastIndexOf(' (')).trim();
        }
        final isAuto = i['isAutoPopulated'] == true || i['isAuto'] == true;
        return {
          'instructionType': i['instructionType']?.toString() ?? '',
          'instructionName': name,
          'description': i['description']?.toString() ?? '',
          'isAutoPopulated': isAuto,
        };
      }).toList(),
      shipmentDetails: shipments.toList(),
      invoices: invoices.map((inv) {
        final number = inv['invoiceNumber']?.toString() ?? '';
        final val = numOrZero(inv['value']);
        final rawDate = inv['invoiceDate'];
        String? formattedDate;
        if (rawDate != null) {
          final parsedDate = DateTime.tryParse(rawDate.toString());
          if (parsedDate != null) {
            formattedDate = dateTimeUtcIso(parsedDate);
          }
        }
        final rawExpiry = inv['expiryDate'];
        String? formattedExpiry;
        if (rawExpiry != null) {
          final parsedExpiry = DateTime.tryParse(rawExpiry.toString());
          if (parsedExpiry != null) {
            formattedExpiry = dateTimeUtcIso(parsedExpiry);
          }
        }
        final eway = (inv['eWaybill'] ?? inv['ewayBill'] ?? '')?.toString().trim() ?? '';
        return {
          'invoiceNumber': number,
          'invoiceDate': formattedDate,
          'value': val,
          'eWaybill': eway.isEmpty ? null : eway,
          'expiryDate': formattedExpiry,
        };
      }).toList(),
      bookingJobs: (isBooking && !dropByConsignor.value) ? const [] : bookingJobsList,
      serviceNetworkId: (isBooking && !dropByConsignor.value) ? null : serviceNetworkResponse.value?['id']?.toString(),
      totalDistance: (isBooking && !dropByConsignor.value) ? null : (serviceNetworkResponse.value?['totalDistance'] as num?),
      submit: submit,

      totalWeight: totalWeightInTons,
      totalVolume: totalVolumeCft,
      totalPackages: shipments.fold<num>(0, (sum, s) => sum + numOrZero(s['quantity'])) +
          articles.fold<num>(0, (sum, a) => sum + a.quantity),

      // Conditionally map unique fields based on FormType
      gcTypeId: isBooking ? null : (selectedCnTypeId.value ?? ''),
      gcDate: isBooking ? null : dateOnlyUtcIso(cnDate.value),
      bookingRequestId: isBooking ? null : selectedBookingId.value,
      customerRef: isBooking ? sanitizeInput(customerRefController.text) : null,
      bookingRequestDate: isBooking ? dateOnlyUtcIso(bookingRequestDate.value) : null,
      gcStatusId: isBooking ? null : editingGcStatusId.value,
      gcNumber: (!isBooking && isCnPrePrinted.value && cnNumberController.text.trim().isNotEmpty)
          ? cnNumberController.text.trim()
          : null,
    ).toMap();
  }

  // ── Edit mode ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> _fetchGcDetails(String id) async {
    final isBooking = formType.value == FormType.bookingRequest;
    final uri = isBooking ? Endpoints.detailsBooking(id) : Endpoints.detailsGc(id);
    final body = isBooking ? CNManagementFilter.fetchBookingDetails : CNManagementFilter.fetchGcDetails;

    final response = await _apiService.postJson(uri, body);

    if (response is Map && response['status'] == 'success') {
      final data = response['data'];
      if (data is Map && data['data'] is Map) {
        return Map<String, dynamic>.from(data['data'] as Map);
      }
    }
    return null;
  }

  Future<void> _fetchParentBookingAttachmentsInto(
    String bookingId,
    String gcId,
    Map<String, dynamic> data,
  ) async {
    try {
      final bookingUri = Endpoints.detailsBooking(bookingId);
      final bookingBody = CNManagementFilter.fetchBookingDetails;
      final bookingRes = await _apiService.postJson(bookingUri, bookingBody);
      if (bookingRes is Map && bookingRes['status'] == 'success') {
        final bookingData = bookingRes['data'];
        if (bookingData is Map && bookingData['data'] is Map) {
          final bookingAttachments = bookingData['data']['attachments'];
          if (bookingAttachments is List && bookingAttachments.isNotEmpty) {
            // Filter out attachments belonging to OTHER consignment notes (GCs)
            final filteredAttachments = bookingAttachments.where((att) {
              if (att is! Map) return false;
              final attachedGcId = att['goodsConsignmentId']?.toString() ?? '';
              // Keep if it is a general booking attachment (no GC ID linked yet)
              // or if it matches this specific GC ID
              return attachedGcId.isEmpty || attachedGcId == gcId;
            }).toList();

            data['attachments'] = filteredAttachments;
            log('Restored filtered attachments from parent booking $bookingId: $filteredAttachments');
          }
        }
      }
    } catch (e) {
      log('Error fetching parent booking attachments: $e');
    }
  }

  Future<void> loadGcForEdit(
    String id, {
    Map<String, dynamic>? prefetchedData,
    bool prefetchedAttempted = false,
    bool customerLookupsPreloaded = false,
    bool parentAttachmentsChecked = false,
  }) async {
    if (isLoadingEdit.value) return;
    try {
      isLoadingEdit.value = true;
      isEditMode.value = true;
      editingGcId.value = id;
      update();

      final data = prefetchedAttempted ? prefetchedData : await _fetchGcDetails(id);
      if (data == null) {
        SnackbarHelper.showError(
          formType.value == FormType.bookingRequest
              ? 'Unable to load booking details'
              : 'Unable to load CN details',
        );
        return;
      }

      // Store the booking number or CN number of the record being edited
      if (formType.value == FormType.bookingRequest) {
        editingGcNumber.value = data['bookingNo']?.toString();
        // Extract and store booking request status
        final brStatusMap = data['brStatus'];
        if (brStatusMap is Map) {
          bookingStatus.value = brStatusMap['codeValue']?.toString() ?? brStatusMap['name']?.toString() ?? '';
        } else if (brStatusMap is String && brStatusMap.isNotEmpty) {
          bookingStatus.value = brStatusMap;
        } else if (data['status'] != null) {
          bookingStatus.value = data['status'].toString();
        }
      } else {
        editingGcNumber.value = data['gcNumber']?.toString();
        if (editingGcNumber.value != null && editingGcNumber.value!.isNotEmpty) {
          cnNumberController.text = editingGcNumber.value!;
        }
        // Extract and store Consignment Note status
        final gcStatusMap = data['gcStatus'];
        if (gcStatusMap is Map) {
          bookingStatus.value = gcStatusMap['codeValue']?.toString() ?? gcStatusMap['name']?.toString() ?? '';
        } else if (gcStatusMap is String && gcStatusMap.isNotEmpty) {
          bookingStatus.value = gcStatusMap;
        } else if (data['status'] != null) {
          bookingStatus.value = data['status'].toString();
        }
      }


      // === UPDATED FALLBACK BLOCK WITH FILTERING ===
      final isBooking = formType.value == FormType.bookingRequest;
      if (!parentAttachmentsChecked &&
          !isBooking &&
          (data['attachments'] == null || (data['attachments'] as List).isEmpty)) {
        final bookingId = data['bookingId']?.toString() ?? '';
        if (bookingId.isNotEmpty) {
          await _fetchParentBookingAttachmentsInto(bookingId, id, data);
        }
      }
      // =============================================

      await _restoreBasicInfo(data, skipCustomerLookups: customerLookupsPreloaded);
      _restoreBranches(data);
      _restoreShippingParties(data);
      _restoreShipmentMeta(data);
      _restoreServices(data);
      _restoreLists(data);

      // Populate related BR/CN items
      if (isBooking) {
        final items = <Map<String, dynamic>>[];
        final seenIds = <String>{};
        final currentBookingNo = (data['bookingNo']?.toString() ?? editingGcNumber.value ?? '').trim();

        void addCnItem(String? id, String? number, [bool? isGcGenerated]) {
          final idStr = (id ?? '').trim();
          final numStr = (number ?? '').trim();
          if (numStr.isEmpty) return;
          if (numStr.toUpperCase().startsWith('BR') || (currentBookingNo.isNotEmpty && numStr == currentBookingNo)) {
            return;
          }
          if (isGcGenerated != null && !isGcGenerated) return;
            final key = idStr.isNotEmpty ? idStr : numStr;
            if (!seenIds.contains(key)) {
              seenIds.add(key);
              items.add({
                'id': idStr.isNotEmpty ? idStr : key,
                'number': numStr,
                'type': 'CN',
              });
          }
        }

        final gcs = data['gcs'];
        if (gcs is List) {
          for (final gc in gcs.whereType<Map>()) {
            final isGen = gc['isGCGenerated'] == true || (gc['gcNumber'] != null && gc['gcNumber'].toString().trim().isNotEmpty);
            addCnItem(gc['id']?.toString(), gc['gcNumber']?.toString() ?? gc['number']?.toString(), isGen);
          }
        } else if (gcs is Map) {
          final isGen = gcs['isGCGenerated'] == true || (gcs['gcNumber'] != null && gcs['gcNumber'].toString().trim().isNotEmpty);
          addCnItem(gcs['id']?.toString(), gcs['gcNumber']?.toString() ?? gcs['number']?.toString(), isGen);
        }

        final goodsConsignments = data['goodsConsignments'];
        if (goodsConsignments is List) {
          for (final gc in goodsConsignments.whereType<Map>()) {
            final isGen = gc['isGCGenerated'] == true || (gc['gcNumber'] != null && gc['gcNumber'].toString().trim().isNotEmpty);
            addCnItem(gc['id']?.toString(), gc['gcNumber']?.toString() ?? gc['number']?.toString(), isGen);
          }
        }

        final goodsConsignment = data['goodsConsignment'];
        if (goodsConsignment is Map) {
          final isGen = goodsConsignment['isGCGenerated'] == true || (goodsConsignment['gcNumber'] != null && goodsConsignment['gcNumber'].toString().trim().isNotEmpty);
          addCnItem(goodsConsignment['id']?.toString(), goodsConsignment['gcNumber']?.toString() ?? goodsConsignment['number']?.toString(), isGen);
        }

        final gc = data['gc'];
        if (gc is Map) {
          final isGen = gc['isGCGenerated'] == true || (gc['gcNumber'] != null && gc['gcNumber'].toString().trim().isNotEmpty);
          addCnItem(gc['id']?.toString(), gc['gcNumber']?.toString() ?? gc['number']?.toString(), isGen);
        }

        final isRootGcGenerated = data['isGCGenerated'] == true;
        final rootGcNumber = data['gcNumber']?.toString() ?? data['gc_number']?.toString() ?? data['goodsConsignmentNumber']?.toString();
        final rootGcId = data['gcId']?.toString() ?? data['goodsConsignmentId']?.toString() ?? data['gc_id']?.toString();
        if (isRootGcGenerated && rootGcNumber != null && rootGcNumber.trim().isNotEmpty) {
          addCnItem(rootGcId, rootGcNumber);
        }

        final shipmentDetails = data['shipmentDetails'];
        if (shipmentDetails is List) {
          for (final sd in shipmentDetails.whereType<Map>()) {
            final sdGcId = sd['gcId']?.toString();
            final sdGcNumber = sd['gcNumber']?.toString() ?? (sd['gc'] is Map ? sd['gc']['gcNumber']?.toString() : null);
            if (sdGcNumber != null && sdGcNumber.isNotEmpty) {
              addCnItem(sdGcId, sdGcNumber, true);
            }
          }
        }

        relatedBrCnItems.assignAll(items);
      } else {
        final items = <Map<String, dynamic>>[];
        final seenIds = <String>{};

        void addBrItem(String? id, String? number) {
          final idStr = (id ?? '').trim();
          final numStr = (number ?? '').trim();
          if (numStr.isNotEmpty || idStr.isNotEmpty) {
            final key = idStr.isNotEmpty ? idStr : numStr;
            if (!seenIds.contains(key)) {
              seenIds.add(key);
              items.add({
                'id': idStr.isNotEmpty ? idStr : key,
                'number': numStr.isNotEmpty ? numStr : idStr,
                'type': 'BR',
              });
            }
          }
        }

        final booking = data['booking'] ?? data['bookingRequest'];
        if (booking is Map) {
          addBrItem(booking['id']?.toString(), booking['bookingNo']?.toString() ?? booking['number']?.toString());
        }

        final rootBookingNo = data['bookingNo']?.toString() ?? data['bookingNumber']?.toString() ?? this.booking.value;
        final rootBookingId = data['bookingId']?.toString() ?? data['bookingRequestId']?.toString() ?? selectedBookingId.value;
        if ((rootBookingNo != null && rootBookingNo.isNotEmpty) || (rootBookingId != null && rootBookingId.isNotEmpty)) {
          addBrItem(rootBookingId, rootBookingNo);
        }

        relatedBrCnItems.assignAll(items);
      }

      // --- ADD THIS BLOCK TO POPULATE INITIAL CACHE KEY WITHOUT CALLING THE API ---
      try {
        final custId = selectedCustomerId.value ?? '';
        final consignorVal = consignor.value ?? '';
        final consigneeVal = consignee.value ?? '';
        final serviceVal = service.value ?? '';
        final dateVal = pickupDate.value;

        double weightInTons = 0.0;
        double volumeCft = 0.0;
        List<String> materialGroups = [];

        if (shipments.isNotEmpty) {
          for (final s in shipments) {
            final w = numOrZero(s['totalWeight']).toDouble();
            final uom = (s['weightUom']?.toString() ?? '').toUpperCase();
            if (uom.contains('KG')) {
              weightInTons += w / 1000.0;
            } else {
              weightInTons += w;
            }
            volumeCft += numOrZero(s['totalVolume']).toDouble();

            final containsVal = s['contains']?.toString() ?? '';
            if (containsVal.isNotEmpty) {
              final mat = materialsByNameCode[containsVal];
              if (mat != null) {
                final group = mat['materialGroup'];
                if (group is Map) {
                  final name = group['name']?.toString() ?? group['nameCode']?.toString() ?? '';
                  if (name.isNotEmpty) materialGroups.add(name);
                } else if (group != null && group.toString().isNotEmpty) {
                  materialGroups.add(group.toString());
                }
              }
            }
          }
          materialGroups = materialGroups.toSet().toList();
        } else {
          final uomVal = loadWeightUom.value ?? '';
          final weightVal = double.tryParse(loadWeightController.text) ?? 0.0;
          if (uomVal.toUpperCase().contains('KG')) {
            weightInTons = weightVal / 1000.0;
          } else {
            weightInTons = weightVal;
          }
        }

        final subServicesStr = (selectedSubServices.toList()..sort()).join(',');
        final matGroupsStr = (materialGroups.toList()..sort()).join(',');
        final dateStr = dateVal != null ? DateFormat('yyyy-MM-dd').format(dateVal) : '';
        final vtId = selectedVehicleTypeId.value ?? '';
        _lastFetchedContractRateKey = '$custId|$consignorVal|$consigneeVal|$serviceVal|$subServicesStr|$dateStr|$weightInTons|$volumeCft|$matGroupsStr|$vtId';
      } catch (_) {
      }
      // ----------------------------------------------------------------------------

      fetchPrePrintedStatus(force: true);
      checkAndFetchServiceNetwork();
      update();
    } catch (e) {
      log('loadGcForEdit error: $e');
      SnackbarHelper.showError(e.toString());
    } finally {
      isLoadingEdit.value = false;
      update();
    }
  }

  /// Initializes the CN Form using data from an existing Booking Request,
  /// pre-filling all applicable customer, shipping, dates, services, and charges.
  Future<void> initFromBookingForCn(String bookingId) async {
    if (isLoadingEdit.value) return;
    try {
      isLoadingEdit.value = true;
      isEditMode.value = false;
      editingGcId.value = null;
      editingGcNumber.value = null;
      formType.value = FormType.cn;
      cnDate.value = DateTime.now();
      update();

      final uri = Endpoints.detailsBooking(bookingId);
      final response = await _apiService.postJson(
        uri,
        CNManagementFilter.fetchBookingDetails,
      );

      if (response is! Map ||
          response['status'] != 'success' ||
          response['data'] == null ||
          response['data']['data'] == null) {
        SnackbarHelper.showError(
          'Unable to load booking details for CN creation',
        );
        return;
      }

      final data = Map<String, dynamic>.from(response['data']['data'] as Map);

      await _restoreBasicInfo(data);
      _restoreBranches(data);
      _restoreShippingParties(data);
      _restoreShipmentMeta(data);
      _restoreServices(data);
      _restoreLists(data);

      // Ensure booking selection is linked
      selectedBookingId.value = bookingId;
      final bNo = data['bookingNo']?.toString() ?? '';
      if (bNo.isNotEmpty) {
        ensureStringOption(bookings, bNo);
        booking.value = bNo;
      }

      // CN Date is current date
      cnDate.value = DateTime.now();

      // Ensure relatedBrCnItems points to this parent booking
      relatedBrCnItems.assignAll([
        {
          'id': bookingId,
          'number': bNo.isNotEmpty ? bNo : bookingId,
          'type': 'BR',
        }
      ]);

      // Trigger contract rate calculation & execution plan sync
      checkAndFetchContractRate(triggeredByShipments: false);
      checkAndFetchServiceNetwork();
      fetchPrePrintedStatus(force: true);
      update();
    } catch (e) {
      log('initFromBookingForCn error: $e');
      SnackbarHelper.showError('Failed to initialize CN from booking: $e');
    } finally {
      isLoadingEdit.value = false;
      update();
    }
  }

  // Restores CN type, customer, and contract; triggers dependent lookups.
  Future<void> _restoreBasicInfo(
    Map<String, dynamic> data, {
    bool skipCustomerLookups = false,
  }) async {
    String cnTypeId = data['gcTypeId']?.toString() ?? '';

    // Fallback: Resolve CN Type ID from 'gcType' if 'gcTypeId' is empty
    if (cnTypeId.isEmpty) {
      final gcTypeVal = data['gcType'];
      if (gcTypeVal is Map) {
        cnTypeId = gcTypeVal['id']?.toString() ?? '';
        if (cnTypeId.isEmpty) {
          final codeVal = gcTypeVal['codeValue']?.toString() ?? gcTypeVal['value']?.toString() ?? '';
          if (codeVal.isNotEmpty) {
            final found = cnTypeOptions.firstWhereOrNull(
                  (e) => e.value.toLowerCase() == codeVal.toLowerCase(),
            );
            if (found != null) {
              cnTypeId = found.id;
            }
          }
        }
      } else if (gcTypeVal is String && gcTypeVal.isNotEmpty) {
        final found = cnTypeOptions.firstWhereOrNull(
              (e) => e.id.toLowerCase() == gcTypeVal.toLowerCase() ||
              e.value.toLowerCase() == gcTypeVal.toLowerCase(),
        );
        if (found != null) {
          cnTypeId = found.id;
        }
      }
    }

    if (cnTypeId.isNotEmpty) {
      final found = cnTypeOptions.firstWhereOrNull((e) => e.id == cnTypeId);
      if (found != null) selectCnTypeByValue(found.value);
    }

    final customerId = data['customerId']?.toString() ?? '';
    final customerName = data['customerName']?.toString() ?? '';
    final custCode = data['customerCode']?.toString() ?? (data['customer'] is Map ? data['customer']['code']?.toString() : null);
    if (customerId.isNotEmpty) {
      selectedCustomerId.value = customerId;
      final found = customerOptions.firstWhereOrNull((e) => e.id == customerId);
      final name = (found?.name ?? customerName).trim();
      ensureStringOption(customers, name);
      customer.value = name.isEmpty ? null : name;
      customerCode.value = custCode ?? found?.code;
      isCustomerPrePrinted.value = false;
      if (!skipCustomerLookups) {
        await Future.wait([
          fetchContracts(customerId: customerId),
          fetchConsignors(customerId: customerId),
          if (formType.value != FormType.bookingRequest)
            fetchBookingList(customerId: customerId),
          fetchBillingParties(customerId: customerId),
        ]);
      }
    }

    final contractId = data['customerContractId']?.toString() ?? '';
    final bpId = data['billingPartyId']?.toString() ?? '';
    final bpName = (data['billingParty'] is Map
        ? data['billingParty']['nameCode']?.toString() ?? ''
        : data['billingPartyName']?.toString() ?? '');
    selectedBillingPartyId.value = bpId.isNotEmpty ? bpId : null;
    billingParty.value = bpName.isNotEmpty ? bpName : null;
    final contractName = (data['customerContract'] is Map
        ? data['customerContract']['nameCode']?.toString() ?? ''
        : '');
    if (contractId.isNotEmpty) {
      selectedContractId.value = contractId;
      final found = contractOptions.firstWhereOrNull((e) => e.id == contractId);
      final name = (found?.name ?? contractName).trim();
      ensureStringOption(contracts, name);
      contract.value = name.isEmpty ? null : name;
    }
  }

  // Restores booking, serving, and delivery branch selections.
  void _restoreBranches(Map<String, dynamic> data) {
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
  }

  // Restores consignor and consignee; their branch values take final precedence.
  void _restoreShippingParties(Map<String, dynamic> data) {
    final consignorId = data['consignorId']?.toString() ?? '';
    if (consignorId.isNotEmpty) {
      final found =
          consignorOptions.firstWhereOrNull((e) => e.id == consignorId);
      final name =
          (found?.name ?? data['consignorName']?.toString() ?? '').trim();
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
      final found =
          consignorOptions.firstWhereOrNull((e) => e.id == consigneeId);
      final name =
          (found?.name ?? data['consigneeName']?.toString() ?? '').trim();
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

    final delBranchIdFromApi = data['deliveryBranchId']?.toString() ??
        (data['deliveryBranch'] is Map ? data['deliveryBranch']['id']?.toString() : null);
    if (delBranchIdFromApi != null && delBranchIdFromApi.isNotEmpty) {
      deliveryBranchId.value = delBranchIdFromApi;
    }
    final srvBranchIdFromApi = data['servingBranchId']?.toString() ??
        (data['servingBranch'] is Map ? data['servingBranch']['id']?.toString() : null);
    if (srvBranchIdFromApi != null && srvBranchIdFromApi.isNotEmpty) {
      servingBranchId.value = srvBranchIdFromApi;
    }
  }

  void _restoreShipmentMeta(Map<String, dynamic> data) {
    final isBooking = formType.value == FormType.bookingRequest;
    if (isBooking) {
      final brDt = cnDateOnly(parseServerDateTime(data['brDateTime'] ?? data['bookingRequestDate']));
      if (brDt != null) bookingRequestDate.value = brDt;
      final customerRefVal = data['customerRef'] ?? data['customerPRRef'];
      if (customerRefVal != null) {
        customerRefController.text = customerRefVal.toString();
      }
      final bId = data['id']?.toString() ?? '';
      if (bId.isNotEmpty) selectedBookingId.value = bId;
      final bNo = data['bookingNo']?.toString() ?? '';
      if (bNo.isNotEmpty) booking.value = bNo;
    } else {
      final cnDt = cnDateOnly(parseServerDateTime(data['gcDate']));
      if (cnDt != null) cnDate.value = cnDt;
    }
    final pickupDt = parseServerDateTime(data['pickupDateTime']);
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
      final v = found?.value;
      if (v != null && v.trim().isNotEmpty) {
        ensureStringOption(riskCovers, v);
        riskCover.value = v.trim();
      }
    }
    final riskAmt = data['riskCoverAmount'];
    if (riskAmt != null) riskCoverAmountController.text = riskAmt.toString();

    final vtObj = data['vehicleType'];
    if (vtObj is Map) {
      final vtId = vtObj['id']?.toString() ?? '';
      // Check multiple possible keys for the name: 'vehicleType', 'name', 'vehicleTypeName'
      final vtName = vtObj['vehicleType']?.toString() ??
          vtObj['name']?.toString() ??
          vtObj['vehicleTypeName']?.toString() ?? '';

      if (vtId.isNotEmpty) {
        selectedVehicleTypeId.value = vtId;
        if (vtName.isNotEmpty) {
          ensureStringOption(vehicleTypes, vtName);
          vehicleType.value = vtName;
        } else {
          // Fallback: lookup name by ID from the loaded options
          final found = vehicleTypeOptions.firstWhereOrNull((e) => e.id == vtId);
          if (found != null) vehicleType.value = found.name;
        }
      }
    } else if (vtObj is String && vtObj.isNotEmpty) {
      // If vehicleType is directly returned as a String (name or ID)
      final found = vehicleTypeOptions.firstWhereOrNull(
              (e) => e.name.toLowerCase() == vtObj.toLowerCase() || e.id == vtObj
      );
      if (found != null) {
        selectedVehicleTypeId.value = found.id;
        vehicleType.value = found.name;
      } else {
        ensureStringOption(vehicleTypes, vtObj);
        vehicleType.value = vtObj;
      }
    } else {
      // Fallback to vehicleTypeId
      final vtId = data['vehicleTypeId']?.toString() ?? '';
      if (vtId.isNotEmpty) {
        selectedVehicleTypeId.value = vtId;
        final found = vehicleTypeOptions.firstWhereOrNull((e) => e.id == vtId);
        if (found != null) vehicleType.value = found.name;
      }
    }

    final bookingIdVal = data['bookingId']?.toString() ?? '';
    if (bookingIdVal.isNotEmpty) {
      selectedBookingId.value = bookingIdVal;

      // Find and pre-select the booking number from the fetched options
      final found = bookingOptions.firstWhereOrNull((e) => e.id == bookingIdVal);
      if (found != null) {
        booking.value = found.bookingNo;
      } else {
        // Fallback: If not found in option lists, check response data directly
        String bNo = '';
        if (data['booking'] is Map) {
          bNo = data['booking']['bookingNo']?.toString() ?? '';
        } else if (data['bookingNo'] != null) {
          bNo = data['bookingNo'].toString();
        }
        if (bNo.isNotEmpty) {
          booking.value = bNo;
          ensureStringOption(bookings, bNo);
        }
      }
    }

    final gcStatusIdVal = data['gcStatusId']?.toString() ?? '';
    if (gcStatusIdVal.isNotEmpty) editingGcStatusId.value = gcStatusIdVal;

    remarksController.text = data['remarks']?.toString() ?? '';
  }

  // Restores service type, sub-service selections, and per-service job selections.
  void _restoreServices(Map<String, dynamic> data) {
    final serviceId = data['transportServiceTypeId']?.toString() ?? '';
    if (serviceId.isNotEmpty) {
      final found = serviceOptions.firstWhereOrNull((e) => e['id'] == serviceId);
      final name = found?['name']?.toString();
      if (name != null && name.trim().isNotEmpty) selectServiceByName(name.trim());
    }

    final transportSubs = data['transportSubService'];
    if (transportSubs is List) {
      final subNames = <String>{};
      for (final it in transportSubs) {
        final sub = (it is Map ? it['subService'] : null);
        final n = (sub is Map ? sub['name'] : null)?.toString().trim();
        if (n != null && n.isNotEmpty) subNames.add(n);
      }
      if (subNames.isNotEmpty) {
        final available =
            subNames.where((n) => subServices.contains(n)).toList();
        setSelectedSubServices(available);
      }
    }

    final bookingServicesList = data['BookingService'];
    if (bookingServicesList is List && additionalServices.isNotEmpty) {
      for (final bs in bookingServicesList) {
        if (bs is! Map) continue;
        final subId = bs['subServiceId']?.toString() ?? '';
        if (subId.isEmpty) continue;
        final idx =
            additionalServices.indexWhere((e) => e.subServiceId == subId);
        if (idx < 0) continue;
        final entry = additionalServices[idx];
        final jobIds = <String>{};
        final rawJobs = bs['bookingServiceJob'];
        if (rawJobs is List) {
          for (final j in rawJobs) {
            if (j is String) {
              if (j.trim().isNotEmpty) jobIds.add(j.trim());
            } else if (j is Map) {
              final jid = j['jobId']?.toString().trim();
              if (jid != null && jid.isNotEmpty) jobIds.add(jid);
            }
          }
        }
        if (jobIds.isNotEmpty) {
          final filtered = entry.jobs
              .where((m) => jobIds.contains(m['id']?.toString()))
              .toList();
          entry.jobs
            ..clear()
            ..addAll(filtered);
        }
        entry.startDate.value =
            cnDateOnly(parseServerDateTime(bs['startDate']));
        entry.endDate.value = cnDateOnly(parseServerDateTime(bs['endDate']));
      }
      additionalServices.refresh();
    }
  }

  // Restores charges, instructions, invoices, and documents.
  void _restoreLists(Map<String, dynamic> data) {
    final rawJobs = data['bookingJobs'];
    originalBookingJobs.clear();
    if (rawJobs is List) {
      originalBookingJobs.addAll(rawJobs.whereType<Map>().map((e) => Map<String, dynamic>.from(e)));
    }

    // Add these debug lines to print response payload in console
    final rawCharges = data['Charge'];

    if (rawCharges is List) {
      final normalized = rawCharges.whereType<Map>().map((e) {
        final map = Map<String, dynamic>.from(e);
        map['isSystem'] = map['isAutoPopulated'] == true || map['isSystem'] == true;

        // Normalize Chargeable
        final isChg = map['chargeable'];
        final chargeableStr = (isChg == true || isChg?.toString().toLowerCase() == 'true') ? 'Yes' : 'No';
        map['chargeableId'] = chargeableStr;
        map['chargeable'] = chargeableStr;

        // Normalize Rate Basis
        final rateBasisCode = map['rateBasisCode']?.toString() ?? '';
        final rateBasisName = map['rateBasisName']?.toString() ?? '';
        map['rateBasisId'] = rateBasisCode;
        map['rateBasis'] = rateBasisName.isNotEmpty ? rateBasisName : rateBasisCode;

        // Normalize Services Included
        final including = map['includingCharge'];
        final List<String> servicesList = [];
        if (including is List) {
          for (final x in including) {
            if (x is String) {
              if (x.isNotEmpty) servicesList.add(x);
            } else if (x is Map) {
              final id = x['chargeTypeId']?.toString() ?? x['chargeType']?['id']?.toString() ?? '';
              if (id.isNotEmpty) servicesList.add(id);
            }
          }
        }
        map['servicesIncluded'] = servicesList;

        // Resolve names of included services
        final servicesNames = servicesList
            .map((id) => chargeTypeOptions
            .firstWhereOrNull((opt) => opt['id'] == id)?['value']
            ?.toString() ?? '')
            .where((name) => name.isNotEmpty)
            .toList();
        map['servicesIncludedNames'] = servicesNames;

        return map;
      }).toList();
      charges.assignAll(normalized);
    }

    final rawInstructions = data['instructions'];
    if (rawInstructions is List) {
      instructions.assignAll(
        rawInstructions
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e)),
      );
    }

    final rawInvoices = data['invoice'];
    if (rawInvoices is List) {
      invoices.assignAll(
        rawInvoices.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
      );
    }

    // Map backend attachments (flat files list) into frontend nested document structures
    final rawAttachments = data['attachments'] ??
        data['documents'] ??
        data['Documents'] ??
        data['supportingDocuments'];

    if (rawAttachments is List) {
      documents.clear();
      final groupedDocs = <String, Map<String, dynamic>>{};

      for (final att in rawAttachments) {
        if (att is! Map) continue;

        // If the item is already structured in a grouped format
        if (att.containsKey('files') && att['files'] is List) {
          documents.add(Map<String, dynamic>.from(att));
          continue;
        }

        final docType = att['documentType']?.toString() ?? '';
        final docNo = att['documentNumber']?.toString() ?? '';
        final desc = att['description']?.toString() ?? '';
        final id = att['id']?.toString() ?? '';

        final path = att['signedUrl']?.toString() ??
            att['attachmentUrl']?.toString() ??
            att['url']?.toString() ??
            att['path']?.toString() ??
            '';
        String name = att['fileName']?.toString() ??
            att['name']?.toString() ??
            '';
        if (name.isEmpty && path.isNotEmpty) {
          if (path.startsWith('http://') || path.startsWith('https://')) {
            name = path.split('?').first.split('/').last;
          } else {
            name = path.split('/').last;
          }
        }
        final size = att['fileSize'] ?? att['size'] ?? 0;

        final fileEntry = {
          'id': id,
          'path': path,
          'name': name,
          'size': size,
        };

        final groupKey = '${docType}_${docNo}';
        if (groupedDocs.containsKey(groupKey)) {
          final existing = groupedDocs[groupKey]!;
          final List<dynamic> existingFiles = existing['files'] as List<dynamic>;
          existingFiles.add(fileEntry);
        } else {
          groupedDocs[groupKey] = {
            'id': id.isNotEmpty ? id : DateTime.now().millisecondsSinceEpoch.toString(),
            'transactionDocumentId': docType,
            'transactionDocument': docType,
            'documentNumber': docNo,
            'description': desc,
            'files': [fileEntry],
          };
        }
      }

      if (groupedDocs.isNotEmpty) {
        documents.addAll(groupedDocs.values.toList());
      }
    }

    // Restore shipments list for edit mode
    final rawShipments = data['shipmentDetails'];
    if (rawShipments is List) {
      shipments.assignAll(
        rawShipments.whereType<Map>().map((e) {
          return parseRestoredShipment(Map<String, dynamic>.from(e));
        }),
      );
    }

    // Restore articles list for edit mode
    final rawArticles = data['articles'];
    if (rawArticles is List) {
      final parsed = rawArticles.whereType<Map>().map((e) {
        final name = e['articleName']?.toString() ?? '';
        // 1. Properly parse category & location names even if they are nested Maps
        final catVal = e['articleCategory'];
        final catName = e['categoryName']?.toString() ??
            (catVal is Map ? catVal['codeValue']?.toString() : catVal?.toString()) ?? '';

        final locVal = e['articleLocation'];
        final locName = e['locationName']?.toString() ??
            (locVal is Map ? locVal['codeValue']?.toString() : locVal?.toString()) ?? '';
        final qty = (e['quantity'] as num?)?.toInt() ?? 1;
        final price = (e['unitPrice'] as num?)?.toDouble() ?? 0.0;

        // 2. Resolve Category ID, Location ID, and Article Master ID from options
        String catId = e['articleCategoryId']?.toString() ?? '';
        String locId = e['articleLocationId']?.toString() ?? '';
        String articleMasterId = e['articleId']?.toString() ?? '';

        if (Get.isRegistered<ArticleController>()) {
          final ac = Get.find<ArticleController>();

          // Resolve category ID by name
          if (catId.isEmpty && catName.isNotEmpty) {
            final foundCat = ac.articleCategories.firstWhereOrNull(
                  (c) => c['value']?.toLowerCase() == catName.toLowerCase(),
            );
            if (foundCat != null) catId = foundCat['id'] ?? '';
          }

          // Resolve location ID by name
          if (locId.isEmpty && locName.isNotEmpty) {
            final foundLoc = ac.articleLocations.firstWhereOrNull(
                  (l) => l['value']?.toLowerCase() == locName.toLowerCase(),
            );
            if (foundLoc != null) locId = foundLoc['id'] ?? '';
          }

          // Resolve Article Master ID by name to avoid join table PK fallback
          if (articleMasterId.isEmpty && name.isNotEmpty) {
            final foundArticle = ac.allArticles.firstWhereOrNull(
                  (a) => a.articleName.toLowerCase() == name.toLowerCase(),
            );
            if (foundArticle != null) articleMasterId = foundArticle.id;
          }
        }

        // Fallback if still empty
        if (articleMasterId.isEmpty) {
          articleMasterId = e['id']?.toString() ?? '';
        }

        final detailsModel = ArticleModel(
          id: articleMasterId,
          articleCategoryId: catId,
          articleLocationId: locId,
          articleCode: e['articleCode']?.toString() ?? '',
          articleName: name,
          nameCode: name,
          fragile: false,
          cratingRequired: e['packingRequired'] == true || e['cratingRequired'] == true,
          weightKg: 0.0,
          pieces: qty,
          installationRequired: false,
          deinstallationRequired: false,
          isActive: true,
        );

        return ArticleItem(
          id: articleMasterId,
          articleName: name,
          articleCode: e['articleCode']?.toString() ?? '',
          articleCategory: catName,
          articleLocation: locName,
          quantity: qty,
          unitPrice: price,
          totalPrice: qty * price,
          packingRequired: e['packingRequired'] == true || e['cratingRequired'] == true,
          details: detailsModel,
        );
      }).toList();
      articles.assignAll(parsed);
    }
  }

  @override
  List<Map<String, dynamic>> buildBookingJobsFromServiceNetwork(
      Map<String, dynamic> networkData,
      String consignorName,
      String consigneeName,
      ) {
    final list = <Map<String, dynamic>>[];
    final totalDistance = networkData['totalDistance'] as num? ?? 0;
    final serviceName = networkData['serviceType']?['serviceName']?['nameCode']?.toString() ??
        networkData['serviceType']?['nameCode']?.toString() ?? '';
    final subServiceName = networkData['subServiceType']?['name']?.toString() ?? '';
    final rawJobs = networkData['subServiceType']?['JobMaster'] as List? ?? [];
    final jobs = rawJobs.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();

    // Sort jobs by sequence if available
    jobs.sort((a, b) {
      final seqA = a['sequence'] as num? ?? 0;
      final seqB = b['sequence'] as num? ?? 0;
      return seqA.compareTo(seqB);
    });

    List<dynamic> mapBookingTasks(List? tasks, Map<String, dynamic>? origJob) {
      if (tasks == null) return [];
      final List<dynamic> origTasks = origJob?['bookingTask'] as List? ?? [];
      return tasks.map((t) {
        if (t is! Map) return t;
        final tName = t['name']?.toString() ?? '';
        final tSeq = (t['sequence'] as num?)?.toInt() ?? 1;

        final origTask = origTasks.firstWhereOrNull((ot) {
          if (ot is! Map) return false;
          return ot['name']?.toString() == tName || ot['sequence'] == tSeq;
        }) as Map<String, dynamic>?;

        final parentTaskId = origTask?['id']?.toString() ?? t['id']?.toString() ?? '';

        final mappedActions = (t['taskActions'] as List? ?? []).map((action) {
          if (action is! Map) return action;
          final actionText = action['actionText']?.toString() ?? '';
          final actionType = action['actionType']?.toString() ?? '';

          final origActions = origTask?['taskActions'] as List? ?? [];
          final origAction = origActions.firstWhereOrNull((oa) {
            if (oa is! Map) return false;
            return oa['actionText']?.toString() == actionText &&
                oa['actionType']?.toString() == actionType;
          }) as Map<String, dynamic>?;

          return {
            if (origAction != null) ...origAction,
            "id": origAction?['id']?.toString() ?? action['id']?.toString() ?? '',
            "taskId": parentTaskId.isNotEmpty ? parentTaskId : (origAction?['taskId']?.toString() ?? action['taskId']?.toString() ?? ''),
            "actionType": actionType,
            "actionText": actionText,
            "mandatory": action['mandatory'] == true,
            "completed": origAction?['completed'] ?? false,
            "completedAt": origAction?['completedAt'],
            "inputCompletedAt": origAction?['inputCompletedAt'],
            "completedById": origAction?['completedById'],
            "remarks": origAction?['remarks'],
          };
        }).toList();

        final mappedInstructions = (t['taskInstructions'] as List? ?? []).map((inst) {
          if (inst is! Map) return inst;
          final instId = inst['instructionId']?.toString() ?? '';

          final origInstructions = origTask?['taskInstructions'] as List? ?? [];
          final origInst = origInstructions.firstWhereOrNull((oi) {
            if (oi is! Map) return false;
            return oi['instructionId']?.toString() == instId;
          }) as Map<String, dynamic>?;

          return {
            if (origInst != null) ...origInst,
            "id": origInst?['id']?.toString() ?? inst['id']?.toString() ?? '',
            "taskId": parentTaskId.isNotEmpty ? parentTaskId : (origInst?['taskId']?.toString() ?? inst['taskId']?.toString() ?? ''),
            "instructionId": instId,
            "remarks": inst['remarks']?.toString() ?? '',
          };
        }).toList();

        return {
          if (origTask != null) ...origTask,
          "id": parentTaskId,
          "name": tName,
          "sequence": tSeq,
          "mandatory": t['mandatory'] == true,
          "taskActions": mappedActions,
          "taskInstructions": mappedInstructions,
        };
      }).toList();
    }

    final network = networkData['network'] as List? ?? [];
    int currentSeq = 1;

    final totalPkgs = shipments.fold<num>(0, (sum, s) => sum + numOrZero(s['quantity'])) +
        articles.fold<num>(0, (sum, a) => sum + a.quantity);
    final totalWt = totalWeightInTons;
    final totalVol = totalVolumeCft;

    for (final j in jobs) {
      final jobType = j['jobType']?.toString() ?? '';
      final isTransport = jobType == 'TRANSPORT';

      final isFtl = isFtlSelected || subServiceName.toUpperCase().contains('FTL');
      final jobNameMap = j['jobName'] as Map?;
      final jNameStr = (jobNameMap?['nameCode'] ?? j['jobName']?.toString() ?? '').toLowerCase().trim();
      final legStr = (j['legBehavior']?.toString() ?? '').toLowerCase().trim();
      final isCombinedPickupDelivery =
          (jobNameMap != null && jobNameMap['pickup'] == true && jobNameMap['delivery'] == true) ||
          (legStr.contains('pickup') && legStr.contains('delivery')) ||
          (jNameStr.contains('pickup') && jNameStr.contains('delivery'));

      final isPickup = isTransport && !isCombinedPickupDelivery && (
        (jobNameMap != null && jobNameMap['pickup'] == true) ||
        legStr == 'pickup' ||
        jNameStr.startsWith('pickup')
      );
      final isLinehaul = isTransport && (
        (jobNameMap != null && jobNameMap['linehaul'] == true) ||
        legStr == 'linehaul' ||
        jNameStr.startsWith('linehaul')
      );
      final isDelivery = isTransport && !isCombinedPickupDelivery && (
        (jobNameMap != null && jobNameMap['delivery'] == true) ||
        legStr == 'delivery' ||
        jNameStr.startsWith('delivery')
      );

      if (isTransport) {
        if (isPickup) {
          if (!isFtl && dropByConsignor.value) {
            continue;
          }
          final origJob = originalBookingJobs.firstWhereOrNull((orig) => isPickupJob(orig));

          final tasks = mapBookingTasks(j['TaskMaster'] as List?, origJob);

          list.add({
            if (origJob != null) ...origJob,
            "id": origJob?['id'] ?? currentSeq,
            "jobId": origJob?['jobId'] ?? j['id']?.toString() ?? '',
            "serviceName": serviceName,
            "subServiceName": subServiceName,
            "from": consignorName,
            "to": networkData['fromGeoName'] ?? '',
            "mode": "Road",
            "distance": 0,
            "transitTime": 0,
            "descriptions": j['descriptions'] ?? '',
            "jobName": j['jobName']?['nameCode'] ?? '',
            "legBehavior": "Pickup",
            "jobType": "TRANSPORT",
            "jobLocation": j['jobLocation'] ?? 'Delivery',
            "sequence": currentSeq,
            "mandatory": j['mandatory'] ?? true,
            "bookingTask": tasks,
            "status": origJob?['status'] ?? "Due",
            "totalPackages": totalPkgs,
            "totalWeight": totalWt,
            "totalVolume": totalVol,
            "totalDistance": totalDistance,
            "startDate": origJob?['startDate'] != null
                ? dateTimeUtcIso(parseServerDateTime(origJob!['startDate']) ?? pickupDate.value)
                : dateTimeUtcIso(pickupDate.value),
            "endDate": origJob?['endDate'] != null
                ? dateTimeUtcIso(parseServerDateTime(origJob!['endDate']) ?? (eddDate.value ?? pickupDate.value))
                : dateTimeUtcIso(eddDate.value ?? pickupDate.value),
          });
          currentSeq++;
        } else if (isLinehaul) {
          for (int i = 0; i < network.length; i++) {
            final hop = network[i];
            final hopSeq = currentSeq;

            final hopOrigJob = originalBookingJobs.firstWhereOrNull((orig) {
              final origSeq = orig['sequence'] as num? ?? 0;
              return origSeq == hopSeq;
            });

            final hopTasks = mapBookingTasks(j['TaskMaster'] as List?, hopOrigJob);

            list.add({
              if (hopOrigJob != null) ...hopOrigJob,
              "id": hopOrigJob?['id'] ?? hopSeq,
              "jobId": hopOrigJob?['jobId'] ?? j['id']?.toString() ?? '',
              "serviceName": serviceName,
              "subServiceName": subServiceName,
              "from": hop['from'] ?? '',
              "to": hop['to'] ?? '',
              "mode": hop['mode'] ?? 'Road',
              "distance": hop['googleKm'] ?? 0,
              "transitTime": hop['transitTime'] ?? 0,
              "descriptions": j['descriptions'] ?? 'Line Haul',
              "jobName": j['jobName']?['nameCode'] ?? 'Linehaul (JOB003)',
              "legBehavior": "Linehaul",
              "jobType": "TRANSPORT",
              "jobLocation": j['jobLocation'] ?? 'Pickup',
              "sequence": hopSeq,
              "mandatory": j['mandatory'] ?? true,
              "bookingTask": hopTasks,
              "status": hopOrigJob?['status'] ?? "Not_Due",
              "totalPackages": totalPkgs,
              "totalWeight": totalWt,
              "totalVolume": totalVol,
              "totalDistance": totalDistance,
              "startDate": hopOrigJob?['startDate'] != null
                  ? dateTimeUtcIso(parseServerDateTime(hopOrigJob!['startDate']) ?? pickupDate.value)
                  : dateTimeUtcIso(pickupDate.value),
              "endDate": hopOrigJob?['endDate'] != null
                  ? dateTimeUtcIso(parseServerDateTime(hopOrigJob!['endDate']) ?? (eddDate.value ?? pickupDate.value))
                  : dateTimeUtcIso(eddDate.value ?? pickupDate.value),
            });
            currentSeq++;
          }
        } else if (isDelivery) {
          if (!isFtl && consigneePickup.value) {
            continue;
          }
          final origJob = originalBookingJobs.firstWhereOrNull((orig) => isDeliveryJob(orig));

          final tasks = mapBookingTasks(j['TaskMaster'] as List?, origJob);

          list.add({
            if (origJob != null) ...origJob,
            "id": origJob?['id'] ?? currentSeq,
            "jobId": origJob?['jobId'] ?? j['id']?.toString() ?? '',
            "serviceName": serviceName,
            "subServiceName": subServiceName,
            "from": networkData['toGeoName'] ?? '',
            "to": consigneeName,
            "mode": "Road",
            "distance": 0,
            "transitTime": 0,
            "descriptions": j['descriptions'] ?? '',
            "jobName": j['jobName']?['nameCode'] ?? '',
            "legBehavior": "Delivery",
            "jobType": "TRANSPORT",
            "jobLocation": j['jobLocation'] ?? 'Pickup',
            "sequence": currentSeq,
            "mandatory": j['mandatory'] ?? false,
            "bookingTask": tasks,
            "status": origJob?['status'] ?? "Not_Due",
            "totalPackages": totalPkgs,
            "totalWeight": totalWt,
            "totalVolume": totalVol,
            "totalDistance": totalDistance,
            "startDate": origJob?['startDate'] != null
                ? dateTimeUtcIso(parseServerDateTime(origJob!['startDate']) ?? pickupDate.value)
                : dateTimeUtcIso(pickupDate.value),
            "endDate": origJob?['endDate'] != null
                ? dateTimeUtcIso(parseServerDateTime(origJob!['endDate']) ?? (eddDate.value ?? pickupDate.value))
                : dateTimeUtcIso(eddDate.value ?? pickupDate.value),
          });
          currentSeq++;
        }
      } else {
        // NON_TRANSPORT job
        final origJob = originalBookingJobs.firstWhereOrNull((orig) {
          final origSeq = orig['sequence'] as num? ?? 0;
          return origSeq == currentSeq;
        });

        final tasks = mapBookingTasks(j['TaskMaster'] as List?, origJob);

        list.add({
          if (origJob != null) ...origJob,
          "id": origJob?['id'] ?? currentSeq,
          "jobId": origJob?['jobId'] ?? j['id']?.toString() ?? '',
          "serviceName": serviceName,
          "subServiceName": subServiceName,
          "from": "",
          "to": "",
          "mode": "",
          "distance": 0,
          "transitTime": 0,
          "descriptions": j['descriptions'] ?? '',
          "jobName": j['jobName']?['nameCode'] ?? '',
          "legBehavior": "",
          "jobType": "NON_TRANSPORT",
          "jobLocation": j['jobLocation'] ?? '',
          "sequence": currentSeq,
          "mandatory": j['mandatory'] ?? false,
          "bookingTask": tasks,
          "status": origJob?['status'] ?? "Not_Due",
          "totalPackages": totalPkgs,
          "totalWeight": totalWt,
          "totalVolume": totalVol,
          "totalDistance": totalDistance,
          "startDate": origJob?['startDate'] != null
              ? dateTimeUtcIso(parseServerDateTime(origJob!['startDate']) ?? pickupDate.value)
              : dateTimeUtcIso(pickupDate.value),
          "endDate": origJob?['endDate'] != null
              ? dateTimeUtcIso(parseServerDateTime(origJob!['endDate']) ?? (eddDate.value ?? pickupDate.value))
              : dateTimeUtcIso(eddDate.value ?? pickupDate.value),
        });
        currentSeq++;
      }
    }

    // If no transport jobs were created from the service network (e.g. direct "Pickup and Delivery" / FTL),
    // or if the service network returned no jobs, generate them from additionalServices
    final hasTransportJob = list.any((item) => item['jobType'] == 'TRANSPORT');
    if (!hasTransportJob) {
      for (final entry in additionalServices) {
        for (final j in entry.jobs) {
          final origJob = originalBookingJobs.firstWhereOrNull((orig) {
            final origSeq = orig['sequence'] as num? ?? 0;
            return origSeq == currentSeq;
          });

          final tasks = mapBookingTasks(
            j['TaskMaster'] as List? ?? j['bookingTask'] as List?,
            origJob,
          );
          final jobNameStr = j['jobName'] is Map
              ? (j['jobName']['nameCode'] ?? j['jobName']['name'] ?? '')
              : (j['jobName']?.toString() ?? j['label']?.toString() ?? 'Pickup And Delivery');

          list.add({
            if (origJob != null) ...origJob,
            "id": origJob?['id'] ?? currentSeq,
            "jobId": origJob?['jobId'] ?? j['id']?.toString() ?? j['jobMasterId']?.toString() ?? '',
            "serviceName": serviceName.isNotEmpty ? serviceName : (j['serviceName'] ?? (service.value ?? entry.serviceName)),
            "subServiceName": subServiceName.isNotEmpty ? subServiceName : (j['subServiceName'] ?? entry.subServiceName),
            "from": consignorName,
            "to": consigneeName,
            "mode": "Road",
            "distance": totalDistance,
            "transitTime": 0,
            "descriptions": j['descriptions'] ?? jobNameStr,
            "jobName": jobNameStr,
            "legBehavior": (j['legBehavior']?.toString().isNotEmpty == true)
                ? j['legBehavior'].toString()
                : "Pickup and Delivery",
            "jobType": (j['jobType']?.toString().isNotEmpty == true) ? j['jobType'].toString() : "TRANSPORT",
            "jobLocation": j['jobLocation'] ?? 'Pickup',
            "sequence": currentSeq,
            "mandatory": j['mandatory'] ?? true,
            "bookingTask": tasks,
            "status": origJob?['status'] ?? (currentSeq == 1 ? "Due" : "Not_Due"),
            "totalPackages": totalPkgs,
            "totalWeight": totalWt,
            "totalVolume": totalVol,
            "totalDistance": totalDistance,
            "startDate": origJob?['startDate'] != null
                ? dateTimeUtcIso(parseServerDateTime(origJob!['startDate']) ?? pickupDate.value)
                : dateTimeUtcIso(pickupDate.value),
            "endDate": origJob?['endDate'] != null
                ? dateTimeUtcIso(parseServerDateTime(origJob!['endDate']) ?? (eddDate.value ?? pickupDate.value))
                : dateTimeUtcIso(eddDate.value ?? pickupDate.value),
          });
          currentSeq++;
        }
      }
    }

    return list;
  }

  void resetFormState() {
    isEditMode.value = false;
    isCnPrePrinted.value = false;
    cnNumberController.clear();
    editingGcId.value = null;
    editingGcNumber.value = null;
    editingGcStatusId.value = null;
    bookingStatus.value = '';
    currentStep.value = 0;

    originalBookingJobs.clear();
    userAddedExecutionJobs.clear();
    relatedBrCnItems.clear();
    rebuildExecutionPlanRows();

    // 1. Clear all observable lists
    documents.clear();
    documentsToDelete.clear();
    charges.clear();
    instructions.clear();
    invoices.clear();
    shipments.clear();
    articles.clear();

    // Clear ArticleController state if registered
    if (Get.isRegistered<ArticleController>()) {
      final ac = Get.find<ArticleController>();
      ac.selectedArticles.clear();
      ac.clearAddForm();
    }

    // 2. Clear basic info selections
    selectedCustomerId.value = null;
    customer.value = null;
    customerCode.value = null;
    selectedBillingPartyId.value = null;
    billingParty.value = null;
    selectedContractId.value = null;
    contract.value = null;
    selectedConsignorId.value = null;
    consignor.value = null;
    selectedConsigneeId.value = null;
    consignee.value = null;
    selectedServiceId.value = null;
    service.value = null;
    selectedSubServices.clear();
    vehicleType.value = null;
    selectedVehicleTypeId.value = null;

    // 3. Clear all Text Editing Controllers
    consignorAddressController.clear();
    consigneeAddressController.clear();
    remarksController.clear();
    riskCoverAmountController.clear();
    loadWeightController.clear();
    ghuDescriptionController.clear();
    ghuQtyController.clear();
    weightController.clear();
    ghuSerialNoController.clear();
    goodsValueController.clear();
    hsnCodeController.clear();
    lengthController.clear();
    widthController.clear();
    heightController.clear();
    chargeRateController.clear();
    chargeValueController.clear();
    taxValueController.clear();
    instructionDescriptionController.clear();
    invoiceNumberController.clear();
    invoiceValueController.clear();
    eWaybillController.clear();
    documentNumberController.clear();
    documentDescriptionController.clear();

    // 4. Reset dates
    cnDate.value = DateTime.now();
    pickupDate.value = DateTime.now();
    rddDate.value = null;
    eddDate.value = null;
  }

  void _debounceContractRateCall() {
    _contractRateTimer?.cancel();
    _contractRateTimer = Timer(const Duration(milliseconds: 500), () {
      checkAndFetchContractRate();
    });
  }

  Future<void> checkAndFetchContractRate({bool triggeredByShipments = false}) async {
    // 1. Block API calls if the form is in the middle of initializing, loading edit details, or loading booking details.
    if (isLoadingEdit.value || isLoadingBootstrap.value || isLoadingBookingDetails.value) {
      return;
    }

    // 2. If there is any shipment/GHU added, and this call is NOT triggered by a shipment change
    // (i.e. triggeredByShipments is false, which means it was triggered by updating first tab fields),
    // then block the call!
    if (shipments.isNotEmpty && !triggeredByShipments) {
      return;
    }

    final custId = selectedCustomerId.value ?? '';
    final consignorVal = consignor.value ?? '';
    final consigneeVal = consignee.value ?? '';
    final serviceVal = service.value ?? '';
    final dateVal = pickupDate.value;

    // Determine weight, volume, and materialGroups based on priority
    double weightInTons = 0.0;
    double volumeCft = 0.0;
    final Map<String, ({double weight, double volume})> groupTotals = {};

    if (shipments.isNotEmpty) {
      // 1. Calculate from shipments
      for (final s in shipments) {
        final w = numOrZero(s['totalWeight']).toDouble();
        final uom = (s['weightUom']?.toString() ?? '').toUpperCase();
        final double itemWeightInTons = uom.contains('KG') ? (w / 1000.0) : w;
        final double itemVolume = numOrZero(s['totalVolume']).toDouble();

        weightInTons += itemWeightInTons;
        volumeCft += itemVolume;

        // Resolve material group name
        String groupName = (s['materialGroup']?.toString() ?? '').trim();
        if (groupName.isEmpty) {
          final containsVal = s['contains']?.toString() ?? '';
          if (containsVal.isNotEmpty) {
            final mat = materialsByNameCode[containsVal];
            if (mat != null) {
              final group = mat['materialGroup'];
              if (group is Map) {
                groupName = (group['codeValue'] ?? group['name'] ?? group['nameCode'] ?? '').toString().trim();
              } else if (group != null) {
                groupName = group.toString().trim();
              }
            }
          }
        }

        if (groupName.isNotEmpty) {
          final existing = groupTotals[groupName] ?? (weight: 0.0, volume: 0.0);
          groupTotals[groupName] = (
            weight: existing.weight + itemWeightInTons,
            volume: existing.volume + itemVolume,
          );
        }
      }
    } else {
      // 2. Calculate from basic info
      final uomVal = loadWeightUom.value ?? '';
      final weightVal = double.tryParse(loadWeightController.text) ?? 0.0;
      if (uomVal.toUpperCase().contains('KG')) {
        weightInTons = weightVal / 1000.0;
      } else {
        weightInTons = weightVal;
      }
    }

    // Convert map to list of objects: [{"name": "...", "weight": ..., "volume": ...}]
    final List<Map<String, dynamic>> materialGroups = groupTotals.entries.map((e) {
      return {
        'name': e.key,
        'weight': e.value.weight,
        'volume': e.value.volume,
      };
    }).toList();

    // 3. Dynamic cache-key dirty check to prevent redundant requests
    final subServicesStr = (selectedSubServices.toList()..sort()).join(',');
    final matGroupsStr = materialGroups.map((m) => '${m['name']}:${m['weight']}:${m['volume']}').join(';');
    final dateStr = dateVal != null ? DateFormat('yyyy-MM-dd').format(dateVal) : '';
    final vtId = selectedVehicleTypeId.value ?? '';
    final currentKey = '$custId|$consignorVal|$consigneeVal|$serviceVal|$subServicesStr|$dateStr|$weightInTons|$volumeCft|$matGroupsStr|$vtId';

    if (currentKey == _lastFetchedContractRateKey) {
      return;
    }

    // If shipments list is empty, we must validate weightVal > 0.
    // If shipments are present, we validate weightInTons > 0.
    final hasValidWeight = weightInTons > 0;

    if (custId.isEmpty ||
        consignorVal.isEmpty ||
        consigneeVal.isEmpty ||
        serviceVal.isEmpty ||
        selectedSubServices.isEmpty ||
        dateVal == null ||
        !hasValidWeight) {
      if (charges.any((e) => e['isSystem'] == true)) {
        charges.removeWhere((e) => e['isSystem'] == true);
        update();
      }
      return; // Restrict API call
    }

    // 4. Cache key immediately to block parallel inflight requests
    _lastFetchedContractRateKey = currentKey;

    try {
      final serviceId = selectedServiceId.value ?? '';
      if (serviceId.isEmpty) return;

      // Extract sub service IDs
      final List<Map<String, String>> serviceSubServiceIds = [];
      if (selectedSubServices.isEmpty) {
        serviceSubServiceIds.add({
          'serviceId': serviceId,
          'subServiceId': '',
        });
      } else {
        for (final subName in selectedSubServices) {
          final subId = subServiceDetailsByName[subName]?['id']?.toString() ?? '';
          if (subId.isNotEmpty) {
            serviceSubServiceIds.add({
              'serviceId': serviceId,
              'subServiceId': subId,
            });
          }
        }
        if (serviceSubServiceIds.isEmpty) {
          serviceSubServiceIds.add({
            'serviceId': serviceId,
            'subServiceId': '',
          });
        }
      }

      final networkData = serviceNetworkResponse.value;
      final distanceVal = networkData != null ? numOrZero(networkData['totalDistance']).toDouble() : 0.0;

      // Helper function to sanitize name by removing trailing parenthesis codes like (SHIP006)
      String sanitizeGeoName(String val) {
        return val.replaceAll(RegExp(r'\s*\([^)]*\)$'), '').trim();
      }

      final payload = {
        'customerId': custId,
        'serviceSubServiceIds': serviceSubServiceIds,
        'fromGeoName': sanitizeGeoName(consignorVal),
        'toGeoName': sanitizeGeoName(consigneeVal),
        'date': DateFormat('yyyy-MM-dd').format(dateVal),
        'weight': weightInTons,
        'weightUom': 'TON',
        'volume': volumeCft,
        'volumeUom': 'CFT',
        'distance': distanceVal,
        'distanceUom': 'KM',
        if (selectedVehicleTypeId.value != null && selectedVehicleTypeId.value!.isNotEmpty)
          'vehicleTypeId': selectedVehicleTypeId.value,
        if (materialGroups.isNotEmpty) 'materialGroups': materialGroups,
      };
      final endpoint = Endpoints.getContractRate();
      debugPrint('==================== [CONTRACT RATE API REQUEST] ====================');
      debugPrint('URL: $endpoint');
      debugPrint('Payload: ${jsonEncode(payload)}');
      debugPrint('=====================================================================');
      final response = await _apiService.postJson(endpoint, payload);

      if (response != null && response['status'] == 'success') {
        final data = response['data'];
        if (data != null) {
          final rates = data['contractRates'] as List?;
          if (rates != null && rates.isNotEmpty) {
            // Remove old system (contract-rate) entries from charges list
            charges.removeWhere((e) => e['isSystem'] == true);

            // Map each rate into charges list
            for (final rate in rates) {
              if (rate is Map) {
                final typeId = rate['chargeTypeId']?.toString() ?? '';
                final typeName = rate['chargeName']?.toString() ?? '';

                final chargeRate = numOrZero(rate['chargeRate']).toDouble();
                final chargeable = rate['chargeable'] == true ? 'Yes' : 'No';
                final rateBasis = rate['rateBasisCode']?.toString() ?? 'PerWeight';

                final chargeValue = numOrZero(rate['chargeValue']).toDouble();
                final taxRate = numOrZero(rate['taxRate']).toDouble();
                final taxValue = numOrZero(rate['taxValue']).toDouble();
                final totalAmount = numOrZero(rate['totalAmount']).toDouble();

                final List<dynamic>? incCharges = rate['includingChargeDetails'];
                final List<String> incChargeIds = (rate['includingCharge'] as List?)?.cast<String>() ?? [];
                final List<String> incChargeNames = incCharges?.map((x) => x['chargeTypeName']?.toString() ?? '').where((n) => n.isNotEmpty).toList() ?? [];

                final systemCharge = {
                  'id': 'system_${rate['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch}',
                  'chargeTypeId': typeId,
                  'chargeName': typeName,
                  'servicesIncluded': incChargeIds,
                  'servicesIncludedNames': incChargeNames,
                  'chargeRate': chargeRate,
                  'chargeableId': chargeable,
                  'chargeable': chargeable,
                  'rateBasisId': rateBasis,
                  'rateBasis': rateBasis,
                  'chargeValue': chargeValue,
                  'taxRate': taxRate,
                  'taxValue': taxValue,
                  'totalAmount': totalAmount,
                  'isSystem': true,
                };
                charges.add(systemCharge);
              }
            }
            update();
            SnackbarHelper.showSuccess(
              response['message']?.toString() ?? 'Charge saved successfully!',
            );
            return;
          }
        }
      }

      // If we reach here, it failed or returned no rates
      charges.removeWhere((e) => e['isSystem'] == true);
      update();
      final errMsg = response?['message']?.toString() ?? 'No contract rate found for given filters';
      SnackbarHelper.showError(errMsg);
    } catch (e) {
      debugPrint('Error fetching contract rates: $e');
    }
  }

  double get totalWeightInTons {
    if (shipments.isNotEmpty) {
      double total = 0.0;
      for (final s in shipments) {
        final w = numOrZero(s['weight']).toDouble();
        final q = numOrZero(s['quantity']).toDouble();
        final uom = s['weightUom']?.toString().toUpperCase() ?? 'KG';
        double wt = w * q;
        if (uom.contains('KG')) {
          wt = wt / 1000.0;
        }
        total += wt;
      }
      return total;
    }
    final weightVal = double.tryParse(loadWeightController.text) ?? 0.0;
    final uomVal = loadWeightUom.value ?? '';
    if (uomVal.toUpperCase().contains('KG')) {
      return weightVal / 1000.0;
    }
    return weightVal;
  }

  double get totalDistanceKm {
    final networkData = serviceNetworkResponse.value;
    return networkData != null ? numOrZero(networkData['totalDistance']).toDouble() : 0.0;
  }

  double get totalVolumeCft {
    double total = 0.0;
    for (final s in shipments) {
      total += numOrZero(s['totalVolume']).toDouble();
    }
    return total;
  }
}
