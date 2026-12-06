import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../../../../../core/utils/snackbar_helper.dart';
import '../../../../../core/utils/url_utils.dart';
import '../../../../../core/widgets/dialogs/image_preview_dialog.dart';

class DepsDocumentPreviewHelper {
  static String extractDocumentPath(Map<String, dynamic> item) {
    final file = item['file'];
    if (file is File && file.path.isNotEmpty) {
      return file.path;
    }

    for (final key in ['filePath', 'url', 'attachmentUrl', 'path', 'signedUrl', 'publicUrl']) {
      final val = item[key];
      if (val is String && val.trim().isNotEmpty) {
        return val.trim();
      }
      if (val is Map) {
        final inner = val['signedUrl'] ?? val['publicUrl'] ?? val['url'] ?? val['path'];
        if (inner is String && inner.trim().isNotEmpty) {
          return inner.trim();
        }
      }
    }

    return '';
  }

  static String resolveDocumentUrl(String raw) {
    return UrlUtils.resolveUrl(raw);
  }

  static bool isImageFile(String pathOrUrl, Map<String, dynamic> item) {
    final typeStr = (item['type'] ?? item['mimeType'] ?? item['transactionDocument'] ?? item['documentType'] ?? '').toString().toLowerCase();
    if (typeStr.contains('image') || typeStr.contains('photo') || typeStr.contains('png') || typeStr.contains('jpg') || typeStr.contains('jpeg')) {
      return true;
    }
    final lower = pathOrUrl.toLowerCase();
    return lower.contains('.jpg') ||
        lower.contains('.jpeg') ||
        lower.contains('.png') ||
        lower.contains('.webp') ||
        lower.contains('.gif') ||
        lower.contains('.bmp');
  }

  static bool isPdfFile(String pathOrUrl, Map<String, dynamic> item) {
    final typeStr = (item['type'] ?? item['mimeType'] ?? item['transactionDocument'] ?? item['documentType'] ?? '').toString().toLowerCase();
    if (typeStr.contains('pdf')) {
      return true;
    }
    final lower = pathOrUrl.toLowerCase();
    return lower.contains('.pdf');
  }

  static void openDocument(BuildContext context, Map<String, dynamic> item) async {
    final rawPath = extractDocumentPath(item);
    if (rawPath.isEmpty) {
      SnackbarHelper.showError('Document file path/URL not available.', title: "Error");
      return;
    }

    final resolvedPath = resolveDocumentUrl(rawPath);
    final docName = item['fileName']?.toString() ??
        item['name']?.toString() ??
        item['transactionDocument']?.toString() ??
        item['documentType']?.toString() ??
        'Document';

    if (isImageFile(resolvedPath, item)) {
      showImagePreviewDialog(context, resolvedPath, docName);
    } else if (isPdfFile(resolvedPath, item)) {
      showPdfPreview(context, resolvedPath, docName);
    } else {
      if (!resolvedPath.startsWith('http') && File(resolvedPath).existsSync()) {
        showPdfPreview(context, resolvedPath, docName);
      } else {
        showImagePreviewDialog(context, resolvedPath, docName);
      }
    }
  }

  static void showPdfPreview(BuildContext context, String path, String title) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final Uint8List pdfBytes;
      if (path.startsWith('http')) {
        final response = await http.get(Uri.parse(path));
        pdfBytes = response.bodyBytes;
      } else {
        pdfBytes = await File(path).readAsBytes();
      }
      if (context.mounted) {
        Navigator.pop(context);
      }

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: title,
      );
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
      }
      SnackbarHelper.showError('Could not open PDF document: $e', title: "Error");
    }
  }
}
