import 'dart:io';
import 'package:flutter/material.dart';
import 'package:transportation/core/widgets/dialogs/common_upload_pod_dialog.dart';
import '../repositories/cn_repository.dart';

/// Shows the Upload POD dialog for a Consignment Note (CN).
void showCnUploadPodDialog(
  BuildContext context, {
  required String cnId,
  required String cnNumber,
  VoidCallback? onSuccess,
}) {
  final repository = CnRepository();

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => CommonUploadPodDialog(
      cnId: cnId,
      cnNumber: cnNumber,
      fetchExistingAttachments: () async {
        final data = await repository.fetchCnPodDetails(cnId);
        if (data != null && data['attachments'] is List) {
          return (data['attachments'] as List)
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
        return [];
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
      }) {
        return repository.saveCnPod(
          cnId: cnId,
          cnNumber: cnNumber,
          podOk: podOk,
          remarks: remarks,
          documentType: documentType,
          documentNumber: documentNumber,
          description: description,
          files: files,
        );
      },
      onSuccess: onSuccess,
    ),
  );
}
