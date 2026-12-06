import 'dart:io';
import 'package:flutter/material.dart';
import 'package:transportation/core/widgets/dialogs/common_upload_pod_dialog.dart';
import '../../controllers/trip_execution_detail_controller.dart';
import '../../models/trip_execution_detail_model.dart';

class TripUploadPodDialog extends StatelessWidget {
  final TripRouteSegmentItem segment;
  final TripConsignmentItem consignment;
  final TripExecutionDetailController controller;

  const TripUploadPodDialog({
    super.key,
    required this.segment,
    required this.consignment,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final cnId = consignment.effectiveCnId;

    return CommonUploadPodDialog(
      cnId: cnId,
      cnNumber: consignment.cnNumber,
      fetchExistingAttachments: () async {
        final atts = <Map<String, dynamic>>[];
        final raw = consignment.rawData;
        if (raw is Map) {
          final gc = (raw['goodsConsignment'] is Map)
              ? raw['goodsConsignment'] as Map
              : (raw['gc'] is Map ? raw['gc'] as Map : null);
          final existing = gc?['attachments'] ?? raw['attachments'] ?? raw['uploadedDocuments'];
          if (existing is List) {
            atts.addAll(existing.whereType<Map>().map((e) => Map<String, dynamic>.from(e)));
          }
        }
        return atts;
      },
      onSave: ({
        required String cnId,
        required String cnNumber,
        required bool podOk,
        required String remarks,
        required String documentType,
        required String documentNumber,
        required String description,
        required List<File> files,
      }) async {
        final success = await controller.submitPodStatus(
          cnId: cnId,
          cnNumber: cnNumber,
          podOk: podOk,
          remarks: remarks,
          documentTypeId: '',
          documentTypeCode: documentType,
          documentNumber: documentNumber,
          description: description,
          files: files,
        );
        return (
          isSuccess: success,
          message: success ? 'POD uploaded successfully.' : 'Failed to upload POD.'
        );
      },
    );
  }
}
