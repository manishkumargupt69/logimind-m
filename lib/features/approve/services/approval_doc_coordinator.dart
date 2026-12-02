import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/features/procurement/gsRn/controllers/gsrn_controller.dart';
import 'package:transportation/features/procurement/gsRn/models/gsrn_model.dart';
import 'package:transportation/features/procurement/gsRn/repositories/gsrn_repository.dart';
import 'package:transportation/features/procurement/gsRn/views/gsrn_detail_sheet.dart';
import 'package:transportation/features/fleetMaintenance/jobSheet/controllers/job_sheet_controller.dart';
import 'package:transportation/features/fleetMaintenance/jobSheet/models/job_sheet_models.dart';
import 'package:transportation/features/fleetMaintenance/jobSheet/views/job_sheet_details_screen.dart';
import 'package:transportation/features/fleetMaintenance/orm/controllers/orm_controller.dart';
import 'package:transportation/features/fleetMaintenance/orm/models/orm_models.dart';
import 'package:transportation/features/fleetMaintenance/orm/views/orm_details_screen.dart';
import 'package:transportation/features/fleetMaintenance/material_management/materialRequest/controllers/material_request_controller.dart';
import 'package:transportation/features/fleetMaintenance/material_management/materialRequest/repositories/material_request_repository.dart';
import 'package:transportation/features/fleetMaintenance/material_management/materialRequest/views/material_request_details_view.dart';
import '../models/approval_model.dart';

class ApprovalDocCoordinator {
  ApprovalDocCoordinator._();

  /// Coordinates safe cross-module navigation to the underlying source document
  static void navigateToDetails({
    required BuildContext context,
    required ApprovalModel approval,
    void Function(BuildContext context, ApprovalModel approval)? fallbackShowDetailsPage,
  }) {
    final docType = approval.documentType?.codeValue?.toString().trim() ?? '';
    final docTypeCode = docType.toLowerCase().replaceAll(' ', '').replaceAll('_', '');
    final docId = approval.targetDocumentId;

    if (docId.isEmpty || docId == 'null') {
      if (fallbackShowDetailsPage != null) {
        fallbackShowDetailsPage(context, approval);
        return;
      }
      final typeLabel = docType.isNotEmpty ? docType : 'Document';
      showCommonDialog(
        title: 'Error',
        message: '$typeLabel ID not found',
        isError: true,
      );
      return;
    }

    switch (docTypeCode) {
      case 'gsrn':
        _openGsRn(context, docId, approval);
        break;

      case 'jobsheet':
        _openJobSheet(docId, approval);
        break;

      case 'orm':
      case 'onroadmaintenance':
        _openOrm(docId, approval);
        break;

      case 'materialrequest':
      case 'mr':
        _openMaterialRequest(docId, approval);
        break;

      default:
        if (fallbackShowDetailsPage != null) {
          fallbackShowDetailsPage(context, approval);
        } else {
          showCommonDialog(
            title: 'Notice',
            message: 'Direct viewer for "$docType" is not available.',
            isError: false,
          );
        }
        break;
    }
  }

  static void _openGsRn(BuildContext context, String docId, ApprovalModel approval) {
    if (!Get.isRegistered<GsRnRepository>()) {
      Get.put(GsRnRepository());
    }
    if (!Get.isRegistered<GsRnController>()) {
      Get.put(GsRnController());
    }

    GSRNHeader gsrnHeader;
    if (approval.rawJson != null) {
      try {
        gsrnHeader = GSRNHeader.fromJson(approval.rawJson!);
      } catch (_) {
        gsrnHeader = GSRNHeader(
          id: docId,
          gsrnNumber: approval.documentName ?? '',
          isPo: false,
          vendorEntity: CommonEntity(),
          itemGroupEntity: CommonEntity(),
          branchEntity: CommonEntity(),
          storeEntity: CommonEntity(),
          gsrnDate: approval.createdAt ?? '',
          gsrnBasisEntity: CommonEntity(),
          gsrnTypeEntity: CommonEntity(),
          deliveryChallan: '',
          invoice: '',
          description: '',
          status: approval.status ?? '',
          details: const [],
        );
      }
    } else {
      gsrnHeader = GSRNHeader(
        id: docId,
        gsrnNumber: approval.documentName ?? '',
        isPo: false,
        vendorEntity: CommonEntity(),
        itemGroupEntity: CommonEntity(),
        branchEntity: CommonEntity(),
        storeEntity: CommonEntity(),
        gsrnDate: approval.createdAt ?? '',
        gsrnBasisEntity: CommonEntity(),
        gsrnTypeEntity: CommonEntity(),
        deliveryChallan: '',
        invoice: '',
        description: '',
        status: approval.status ?? '',
        details: const [],
      );
    }

    openGsRnDetailSheet(context, gsrnHeader);
  }

  static void _openJobSheet(String docId, ApprovalModel approval) {
    if (!Get.isRegistered<JobSheetController>()) {
      Get.put(JobSheetController());
    }

    final record = JobSheetRecord(
      id: docId,
      jobSheetNumber: approval.documentName ?? '',
    );

    Get.to(
      () => JobSheetDetailsScreen(
        jobSheet: record,
        appBarTitle: 'Job Sheet Details',
      ),
      arguments: record,
    );
  }

  static void _openOrm(String docId, ApprovalModel approval) {
    if (!Get.isRegistered<OrmController>()) {
      Get.put(OrmController());
    }

    OrmRecord ormRecord;
    if (approval.rawJson != null) {
      try {
        ormRecord = OrmRecord.fromJson(approval.rawJson!);
      } catch (_) {
        ormRecord = OrmRecord(
          id: docId,
          ormNumber: approval.documentName ?? '',
          ormDate: approval.createdAt ?? '',
          ormCreationDateTime: approval.createdAt ?? '',
          approxAmount: approval.amount ?? 0,
          approvedAmount: approval.amount ?? 0,
          createTripAdvanceForOrm: false,
          createdAt: approval.createdAt ?? '',
        );
      }
    } else {
      ormRecord = OrmRecord(
        id: docId,
        ormNumber: approval.documentName ?? '',
        ormDate: approval.createdAt ?? '',
        ormCreationDateTime: approval.createdAt ?? '',
        approxAmount: approval.amount ?? 0,
        approvedAmount: approval.amount ?? 0,
        createTripAdvanceForOrm: false,
        createdAt: approval.createdAt ?? '',
      );
    }

    Get.to(
      () => OrmDetailsScreen(
        ormRecord: ormRecord,
        appBarTitle: 'ORM Details',
      ),
      arguments: ormRecord,
    );
  }

  static void _openMaterialRequest(String docId, ApprovalModel approval) {
    if (!Get.isRegistered<MaterialRequestRepository>()) {
      Get.put(MaterialRequestRepository());
    }
    if (!Get.isRegistered<MaterialRequestController>()) {
      Get.put(MaterialRequestController());
    }

    Get.to(
      () => MaterialRequestDetailsView(mrId: docId),
    );
  }
}
