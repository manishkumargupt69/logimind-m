import 'dart:io';
import 'package:get/get.dart';
import '../../../../core/mixins/pagination_mixin.dart';
import '../../../../core/services/api/api_service.dart';
import '../../../../core/utils/snackbar_helper.dart';
import '../../../../core/widgets/dialogs/common_confirmation_dialog.dart';
import '../../../../core/widgets/dialogs/common_dialog.dart';
import '../../../../routes/app_routes.dart';
import '../models/deps_model.dart';
import '../repositories/deps_repository.dart';

class DepsController extends GetxController with PaginationMixin<DepsModel> {
  final DepsRepository _repository;

  DepsController({DepsRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<DepsRepository>()
                ? Get.find<DepsRepository>()
                : Get.put(DepsRepository()));

  final RxString searchQuery = ''.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;

  @override
  void onInit() {
    super.onInit();
    limit.value = 25;
    refreshList();
  }

  @override
  Future<PaginationResult<DepsModel>> fetchPage({
    required int page,
    required int limit,
  }) async {
    final res = await _repository.fetchDepsList(
      page: page,
      limit: limit,
      search: searchQuery.value,
      activeFilters: activeFilters,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
    );

    if (res != null && res['status'] == 'success') {
      final dataObj = res['data'];
      if (dataObj is Map) {
        final totalRec = int.tryParse(dataObj['totalRecords']?.toString() ?? '') ?? 0;
        final totalPgs = int.tryParse(dataObj['totalPages']?.toString() ?? '') ?? 1;
        final listRaw = dataObj['data'];
        if (listRaw is List) {
          final parsed = listRaw
              .whereType<Map>()
              .map((e) => DepsModel.fromJson(Map<String, dynamic>.from(e)))
              .where((e) => e.id.isNotEmpty)
              .toList();

          return PaginationResult(
            items: parsed,
            totalPages: totalPgs,
            totalRecords: totalRec,
          );
        }
      }
    }

    throw Exception(
      (res != null ? res['message'] : null)?.toString() ??
          'Failed to load DEPS records',
    );
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    refreshList();
  }

  // Form State
  final RxnString editingDepsId = RxnString();
  final RxBool isLoadingDetails = false.obs;
  final RxnString selectedGcId = RxnString();
  final Rxn<Map<String, dynamic>> selectedGcDetails = Rxn<Map<String, dynamic>>();
  final RxBool isLoadingGcDetails = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxList<Map<String, dynamic>> availablePackageSerials = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> incidentsList = <Map<String, dynamic>>[].obs;
  final RxList<String> documentTypeCategories = <String>[
    "Customer Claim Document",
    "Damage Report",
    "Incident Photo",
    "Insurance Document",
    "Investigation Report",
    "Other",
    "Proof of Delivery",
    "Recovery / Settlement Proof",
  ].obs;

  Future<void> fetchDocumentTypes() async {
    final categories = await _repository.fetchDocumentTypes();
    if (categories.isNotEmpty) {
      documentTypeCategories.value = categories;
    }
  }

  bool get isEditMode => editingDepsId.value != null && editingDepsId.value!.isNotEmpty;

  void clearForm() {
    editingDepsId.value = null;
    selectedGcId.value = null;
    selectedGcDetails.value = null;
    availablePackageSerials.clear();
    incidentsList.clear();
  }

  // Detail View State
  final RxBool isLoadingDetailView = false.obs;
  final Rxn<Map<String, dynamic>> detailViewData = Rxn<Map<String, dynamic>>();

  Future<void> loadDepsDetail(String depsId) async {
    isLoadingDetailView.value = true;
    detailViewData.value = null;
    try {
      final details = await _repository.fetchDepsDetails(depsId);
      if (details != null) {
        detailViewData.value = details;
      } else {
        showCommonDialog(
          title: 'Error',
          message: 'Failed to load DEPS details',
          isError: true,
        );
      }
    } catch (e) {
      showCommonDialog(
        title: 'Error',
        message: 'Error loading DEPS details: $e',
        isError: true,
      );
    } finally {
      isLoadingDetailView.value = false;
    }
  }

  Future<void> openEditForm(String depsId) async {
    clearForm();
    editingDepsId.value = depsId;
    isLoadingDetails.value = true;

    try {
      final details = await _repository.fetchDepsDetails(depsId);
      if (details == null) {
        showCommonDialog(
          title: 'Error',
          message: 'Failed to fetch DEPS details',
          isError: true,
        );
        return;
      }

      final cnObj = details['cn'] as Map<String, dynamic>?;
      final cnId = details['cnId']?.toString() ?? cnObj?['id']?.toString() ?? '';

      selectedGcId.value = cnId;

      // Extract details into selectedGcDetails
      selectedGcDetails.value = {
        'id': cnId,
        'gcNumber': cnObj?['gcNumber'] ?? details['gcNumber'] ?? '—',
        'gcDate': cnObj?['gcDate'] ?? details['createdAt'] ?? '—',
        'totalPackages': cnObj?['totalPackages'] ?? details['totalPackages'] ?? 0,
        'bookingRequestId': details['bookingRequestId'],
        'bookingBranchId': details['bookingBranchId'],
        'deliveryBranchId': details['deliveryBranchId'],
        'customerId': details['customerId'],
        'consignorId': details['consignorId'],
        'consignorName': details['consignorName'],
        'consigneeId': details['consigneeId'],
        'consigneeName': details['consigneeName'],
        'customer': details['customer'],
        'consignor': details['consignor'],
        'consignee': details['consignee'],
      };

      // Populate package serials exclusively from labelSerials if available
      final List<Map<String, dynamic>> packages = [];
      final shipmentDetails = cnObj?['shipmentDetails'] as List? ?? details['shipmentDetails'] as List? ?? [];
      for (final ship in shipmentDetails) {
        if (ship is Map) {
          final labelSerials = ship['labelSerials'];
          if (labelSerials is List) {
            for (final label in labelSerials) {
              if (label is Map) {
                packages.add(Map<String, dynamic>.from(label));
              } else if (label != null && label.toString().isNotEmpty) {
                packages.add({'serialNo': label.toString()});
              }
            }
          }
        }
      }
      availablePackageSerials.value = packages;

      // Extract incidents
      final List<Map<String, dynamic>> loadedIncidents = [];
      final rawIncidents = details['incidents'] as List? ?? [];
      for (final inc in rawIncidents) {
        if (inc is Map) {
          final photosVideos = inc['photosVideos'] as List? ?? inc['attachments'] as List? ?? [];
          final List<Map<String, dynamic>> attList = [];
          for (final pv in photosVideos) {
            if (pv is Map) {
              final urlObj = pv['attachmentUrl'] ?? pv['url'] ?? pv['signedUrl'] ?? pv['publicUrl'];
              String? fileUrl;
              if (urlObj is Map) {
                fileUrl = urlObj['signedUrl']?.toString() ?? urlObj['publicUrl']?.toString() ?? urlObj['url']?.toString();
              } else if (urlObj is String && urlObj.trim().isNotEmpty && urlObj.trim() != 'null') {
                fileUrl = urlObj.trim();
              }
              final directSigned = pv['signedUrl'] ?? pv['publicUrl'];
              if ((fileUrl == null || fileUrl.isEmpty || fileUrl == 'null') &&
                  directSigned is String &&
                  directSigned.trim().isNotEmpty &&
                  directSigned.trim() != 'null') {
                fileUrl = directSigned.trim();
              }

              if (fileUrl != null && fileUrl.isNotEmpty && fileUrl != 'null') {
                attList.add({
                  'transactionDocument': pv['documentType'] ?? pv['transactionDocument'] ?? 'Customer Claim Document',
                  'documentNumber': pv['documentNumber']?.toString() ?? '',
                  'description': pv['description']?.toString() ?? '',
                  'fileName': pv['name']?.toString() ?? pv['fileName']?.toString() ?? 'Attachment',
                  'filePath': fileUrl,
                  'url': fileUrl,
                });
              }
            }
          }

          loadedIncidents.add({
            'id': inc['id'],
            'depsIncidentNumber': inc['depsIncidentNumber']?.toString(),
            'depsType': inc['depsType'] ?? 'Damage',
            'depsReasonId': inc['depsReasonId'] ?? inc['depsReason']?['id'],
            'depsReasonName': inc['depsReason']?['codeValue'] ?? inc['depsReasonId'] ?? '—',
            'incidentLocation': inc['incidentLocation'],
            'incidentEvent': inc['incidentEvent'],
            'reportingDateTime': inc['incidentReportingDateTime'] ?? inc['incidentDateTime'],
            'incidentDateTime': inc['incidentDateTime'],
            'incidentPkgQty': inc['incidentPkgQty'] ?? 1,
            'packageSerials': (inc['packageNumbers'] as List?)?.map((e) => e.toString()).toList() ?? [],
            'cnInvoiceQty': inc['cnInvoiceQty'] ?? 0,
            'cnInvoiceValue': inc['cnInvoiceValue']?.toString() ?? '',
            'claimAmount': inc['incidentClaimAmount']?.toString() ?? '',
            'sealStatus': inc['sealStatus']?.toString() ?? '',
            'reportedBy': inc['incidentReportedBy'] ?? 'Internal',
            'itemDescription': inc['incidentDescription'] ?? '',

            'investigatorId': inc['investigatorId'],
            'investigatorName': inc['investigatorName'],
            'investigationFindingId': inc['investigationFindingId'] ?? inc['investigationFinding']?['id'],
            'investigationFindingName': inc['investigationFinding']?['codeValue'],
            'incidentStatusId': inc['depsIncidentStatusId'] ?? inc['depsIncidentStatus']?['id'],
            'incidentStatusName': inc['depsIncidentStatus']?['codeValue'],
            'assessedClaimAmount': inc['assessedClaimAmount']?.toString() ?? '',
            'recoverySettledAmount': inc['recoverySettledAmount']?.toString() ?? '',
            'settlementModeId': inc['recoverySettlementModeId'] ?? inc['recoverySettlementMode']?['id'],
            'settlementModeName': inc['recoverySettlementMode']?['codeValue'],
            'findingRemarks': inc['investigationFindingRemarks'] ?? '',
            'supervisorRemarks': inc['supervisorRemarks'] ?? '',
            'responsiblePersons': (inc['responsiblePersons'] as List?)?.map((r) => Map<String, dynamic>.from(r as Map)).toList() ?? [],
            'attachments': attList,
          });
        }
      }

      incidentsList.value = loadedIncidents;

      Get.toNamed(AppRoutes.depsForm);
    } catch (e) {
      showCommonDialog(
        title: 'Error',
        message: 'Error loading DEPS details: $e',
        isError: true,
      );
    } finally {
      isLoadingDetails.value = false;
    }
  }

  Future<void> onGcSelected(String? gcId, {Map<String, dynamic>? initialDetails}) async {
    if (gcId == selectedGcId.value && initialDetails == null) {
      return;
    }

    if (incidentsList.isNotEmpty && gcId != selectedGcId.value) {
      final confirm = await Get.dialog<bool>(
        CommonConfirmationDialog(
          title: 'change_consignment'.tr,
          message: 'change_consignment_confirm_msg'.tr,
          confirmText: 'continue_text'.tr,
          cancelText: 'cancel'.tr,
        ),
      ) ?? false;

      if (!confirm) {
        selectedGcId.refresh();
        return;
      }
    }

    selectedGcId.value = gcId;
    incidentsList.clear();

    if (gcId == null || gcId.isEmpty) {
      selectedGcDetails.value = null;
      availablePackageSerials.clear();
      return;
    }

    if (initialDetails != null) {
      selectedGcDetails.value = initialDetails;
    }

    isLoadingGcDetails.value = true;
    try {
      final details = await _repository.fetchGcDetails(gcId);
      if (details != null) {
        selectedGcDetails.value = details;

        // Extract labelSerials exclusively from shipmentDetails
        final List<Map<String, dynamic>> packages = [];
        final shipmentDetails = details['shipmentDetails'] as List? ?? [];
        for (final ship in shipmentDetails) {
          if (ship is Map) {
            final labelSerials = ship['labelSerials'];
            if (labelSerials is List) {
              for (final label in labelSerials) {
                if (label is Map) {
                  packages.add(Map<String, dynamic>.from(label));
                } else if (label != null && label.toString().isNotEmpty) {
                  packages.add({'serialNo': label.toString()});
                }
              }
            }
          }
        }
        availablePackageSerials.value = packages;
      }
    } catch (e) {
      showCommonDialog(
        title: 'Error',
        message: 'Failed to load GC details: $e',
        isError: true,
      );
    } finally {
      isLoadingGcDetails.value = false;
    }
  }

  void addIncident(Map<String, dynamic> incidentData) {
    incidentsList.add(incidentData);
  }

  void updateIncident(int index, Map<String, dynamic> incidentData) {
    if (index >= 0 && index < incidentsList.length) {
      incidentsList[index] = incidentData;
      incidentsList.refresh();
    }
  }

  void removeIncident(int index) {
    if (index >= 0 && index < incidentsList.length) {
      incidentsList.removeAt(index);
    }
  }

  Future<bool> submitDepsForm() async {
    final gc = selectedGcDetails.value;
    if (gc == null || selectedGcId.value == null || selectedGcId.value!.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select a Consignment/GC number first',
        isError: true,
      );
      return false;
    }

    if (incidentsList.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please add at least 1 incident before submitting.',
        isError: true,
      );
      return false;
    }

    isSubmitting.value = true;
    try {
      final cnId = gc['id']?.toString() ?? selectedGcId.value ?? '';
      final bookingRequestId = gc['bookingRequestId']?.toString() ?? gc['bookingRequest']?['id']?.toString() ?? '';
      final bookingBranchId = gc['bookingBranchId']?.toString() ?? gc['bookingBranch']?['id']?.toString() ?? '';
      final deliveryBranchId = gc['deliveryBranchId']?.toString() ?? gc['deliveryBranch']?['id']?.toString() ?? '';
      final customerId = gc['customerId']?.toString() ?? gc['customer']?['id']?.toString() ?? '';
      final consignorId = gc['consignorId']?.toString() ?? gc['consignor']?['id']?.toString() ?? '';
      final consigneeId = gc['consigneeId']?.toString() ?? gc['consignee']?['id']?.toString() ?? '';

      final consignorName = () {
        if (gc['consignorName'] != null) return gc['consignorName'].toString();
        if (gc['consignor'] is Map) {
          final c = gc['consignor'] as Map;
          return (c['nameCode'] ?? c['name'] ?? '—').toString();
        }
        return '—';
      }();

      final consigneeName = () {
        if (gc['consigneeName'] != null) return gc['consigneeName'].toString();
        if (gc['consignee'] is Map) {
          final c = gc['consignee'] as Map;
          return (c['nameCode'] ?? c['name'] ?? '—').toString();
        }
        return '—';
      }();

      final List<Map<String, dynamic>> processedIncidents = [];
      final List<Map<String, dynamic>> filesMetaList = [];
      final List<MultipartFilePath> multipartFiles = [];

      for (int incIdx = 0; incIdx < incidentsList.length; incIdx++) {
        final inc = incidentsList[incIdx];
        final List<Map<String, dynamic>> photosVideos = [];

        final attachments = inc['attachments'] as List? ?? [];
        for (int attIdx = 0; attIdx < attachments.length; attIdx++) {
          final att = attachments[attIdx] as Map<String, dynamic>;
          final file = att['file'] as File?;
          final filePath = att['filePath'] as String? ?? file?.path;

          if (filePath != null && filePath.isNotEmpty) {
            final fileName = att['fileName']?.toString() ?? filePath.split('/').last.split('\\').last;
            final docType = att['transactionDocument']?.toString() ?? 'Customer Claim Document';
            final docNum = att['documentNumber']?.toString() ?? '';
            final desc = att['description']?.toString() ?? '';

            int fileSize = 0;
            bool fileExists = false;
            if (file != null) {
              try {
                fileExists = await file.exists();
                if (fileExists) {
                  fileSize = await file.length();
                }
              } catch (_) {
                fileExists = false;
                fileSize = 0;
              }
            }

            final ext = fileName.split('.').last.toLowerCase();
            final mimeType = (ext == 'pdf')
                ? 'application/pdf'
                : (ext == 'jpg' || ext == 'jpeg')
                    ? 'image/jpeg'
                    : 'image/png';

            final uniqueId = 'att_${DateTime.now().millisecondsSinceEpoch}_${incIdx}_$attIdx';
            final multipartName = '${uniqueId}_$fileName';

            photosVideos.add({
              "id": uniqueId,
              "name": fileName,
              "attachmentUrl": att['url'],
              "type": mimeType,
              "size": fileSize,
              "documentType": docType,
              "documentNumber": docNum,
              "description": desc,
            });

            if (fileExists && file != null) {
              filesMetaList.add({
                "id": uniqueId,
                "name": multipartName,
                "size": fileSize,
                "type": mimeType,
                "lastModified": DateTime.now().millisecondsSinceEpoch,
                "originalFile": {},
                "documentType": docType,
                "documentNumber": docNum,
                "description": desc,
                "uniqueId": uniqueId,
                "incidentIndex": incIdx,
              });

              multipartFiles.add(MultipartFilePath(
                field: 'files',
                path: filePath,
                filename: multipartName,
              ));
            }
          }
        }

        processedIncidents.add({
          if (inc['id'] != null) "id": inc['id'],
          if (inc['depsIncidentNumber'] != null) "depsIncidentNumber": inc['depsIncidentNumber'],
          "depsType": inc['depsType'] ?? 'Damage',
          "depsReasonId": inc['depsReasonId'],
          "incidentLocation": inc['incidentLocation'],
          "incidentEvent": inc['incidentEvent'],
          "incidentDateTime": inc['incidentDateTime'],
          "incidentReportingDateTime": inc['reportingDateTime'] ?? inc['incidentDateTime'],
          "incidentDescription": inc['itemDescription'] ?? '',
          "incidentReportedBy": inc['reportedBy'] ?? 'Internal',
          "customerRefNo": null,
          "incidentClaimAmount": double.tryParse(inc['claimAmount']?.toString() ?? '0') ?? 0,
          "incidentPkgQty": int.tryParse(inc['incidentPkgQty']?.toString() ?? '1') ?? 1,
          "packageNumbers": (inc['packageSerials'] as List?)?.map((e) => e.toString()).toList() ?? [],
          "cnInvoiceQty": inc['cnInvoiceQty'] ?? 0,
          "cnInvoiceValue": double.tryParse(inc['cnInvoiceValue']?.toString() ?? ''),
          "sealStatus": inc['sealStatus'] ?? '',
          if (isEditMode && inc['investigatorId'] != null) "investigatorId": inc['investigatorId'],
          if (isEditMode && inc['investigationFindingId'] != null) "investigationFindingId": inc['investigationFindingId'],
          if (isEditMode && inc['incidentStatusId'] != null) "depsIncidentStatusId": inc['incidentStatusId'],
          if (isEditMode && inc['assessedClaimAmount'] != null && inc['assessedClaimAmount'].toString().isNotEmpty)
            "assessedClaimAmount": double.tryParse(inc['assessedClaimAmount'].toString()),
          if (isEditMode && inc['recoverySettledAmount'] != null && inc['recoverySettledAmount'].toString().isNotEmpty)
            "recoverySettledAmount": double.tryParse(inc['recoverySettledAmount'].toString()),
          if (isEditMode && inc['settlementModeId'] != null) "recoverySettlementModeId": inc['settlementModeId'],
          if (isEditMode && inc['findingRemarks'] != null && inc['findingRemarks'].toString().isNotEmpty)
            "investigationFindingRemarks": inc['findingRemarks'],
          if (isEditMode && inc['supervisorRemarks'] != null && inc['supervisorRemarks'].toString().isNotEmpty)
            "supervisorRemarks": inc['supervisorRemarks'],
          if (isEditMode && inc['responsiblePersons'] != null)
            "responsiblePersons": (inc['responsiblePersons'] as List).map((r) {
              final rMap = Map<String, dynamic>.from(r as Map);
              return {
                if (rMap['id'] != null) "id": rMap['id'],
                if (rMap['depsIncidentId'] != null || inc['id'] != null)
                  "depsIncidentId": rMap['depsIncidentId'] ?? inc['id'],
                "roleId": rMap['roleId'],
                if (rMap['roleName'] != null) "roleName": rMap['roleName'],
                "userId": rMap['userId'],
                if (rMap['userName'] != null) "userName": rMap['userName'],
                "recoveryPercentage": double.tryParse(rMap['recoveryPercentage']?.toString() ?? '0') ?? 0,
                "recoveryAmount": double.tryParse(rMap['recoveryAmount']?.toString() ?? '0') ?? 0,
                "remarks": rMap['remarks'],
              };
            }).toList(),
          "photosVideos": photosVideos,
        });
      }

      final dataPayload = <String, dynamic>{
        "cnId": cnId,
        "bookingRequestId": bookingRequestId,
        "bookingBranchId": bookingBranchId,
        "deliveryBranchId": deliveryBranchId,
        "customerId": customerId,
        "consignorId": consignorId,
        "consignorName": consignorName,
        "consigneeId": consigneeId,
        "consigneeName": consigneeName,
        "remarks": "",
        "incidents": processedIncidents,
      };

      final Map<String, dynamic>? res;
      if (isEditMode) {
        res = await _repository.submitUpdateDeps(
          depsId: editingDepsId.value!,
          dataPayload: dataPayload,
          filesMetaList: filesMetaList,
          files: multipartFiles,
        );
      } else {
        res = await _repository.submitAddDeps(
          dataPayload: dataPayload,
          filesMetaList: filesMetaList,
          files: multipartFiles,
        );
      }

      if (res != null && (res['status']?.toString().toLowerCase() == 'success' || res['success'] == true)) {
        SnackbarHelper.showSuccess(
          res['message']?.toString() ?? (isEditMode ? 'DEPS record updated successfully.' : 'DEPS record created successfully.'),
          title: "Success",
        );
        clearForm();
        refreshList();
        return true;
      } else {
        showCommonDialog(
          title: 'Error',
          message: res?['message']?.toString() ?? 'Failed to save DEPS record',
          isError: true,
        );
        return false;
      }
    } catch (e) {
      showCommonDialog(
        title: 'Error',
        message: 'Error submitting DEPS form: $e',
        isError: true,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> saveInvestigation({
    required String incidentId,
    required Map<String, dynamic> payload,
  }) async {
    isSubmitting.value = true;
    try {
      final res = await _repository.saveInvestigation(
        incidentId: incidentId,
        payload: payload,
      );

      if (res != null &&
          (res['status']?.toString().toLowerCase() == 'success' ||
              res['success'] == true ||
              res['status'] == 200)) {
        SnackbarHelper.showSuccess(
          res['message']?.toString() ?? 'Investigation saved successfully.',
          title: "Success",
        );
        return true;
      } else {
        showCommonDialog(
          title: 'Error',
          message: res?['message']?.toString() ?? 'Failed to save investigation',
          isError: true,
        );
        return false;
      }
    } catch (e) {
      showCommonDialog(
        title: 'Error',
        message: 'Error saving investigation: $e',
        isError: true,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
