import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:http/http.dart' as http;
import 'package:transportation/core/widgets/widgets.dart';
import '../../controllers/job_sheet_form_controller.dart';
import 'steps_shared_widgets.dart';

class Step6Documents extends GetView<JobSheetFormController> {
  const Step6Documents({super.key});

  void _showUploadSourceBottomSheet(BuildContext context, {required BuildContext dialogContext}) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      backgroundColor: Colors.white,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Upload Files',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      controller.pickDocumentFromCamera(context);
                    },
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.photo_camera,
                            size: 32,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Camera',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      controller.pickDocumentFromGallery();
                    },
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_outlined,
                            size: 32,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Gallery',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDocumentFormDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final colorScheme = theme.colorScheme;

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(dialogContext).size.height * 0.85,
              maxWidth: MediaQuery.of(dialogContext).size.width * 0.95,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Upload Document',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(() {
                            final count = controller.uploadedDocs.length;
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$count Added',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          controller.tempDocFileName.value = '';
                          controller.tempDocFilePath.value = '';
                          controller.tempDocFileSize.value = 0;
                          Navigator.of(dialogContext).pop();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Obx(() {
                          if (controller.isLoadingDocumentTypes.value) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          if (controller.documentCategories.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(
                                'No document categories available.',
                                style: TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            );
                          }
                          return SearchableDropdown<String>(
                            label: 'Transaction Document *',
                            hint: 'Select document type',
                            value: controller.selectedDocType.value.isEmpty
                                ? null
                                : controller.selectedDocType.value,
                            items: controller.documentCategories
                                .map((cat) => SearchableDropdownItem(value: cat, label: cat))
                                .toList(),
                            onChanged: (val) => controller.selectedDocType.value = val ?? '',
                          );
                        }),
                        const SizedBox(height: 12),

                        CustomTextField(
                          label: 'Document Number',
                          hintText: 'Enter document number',
                          controller: controller.docNumberCtrl,
                          onChanged: (val) => controller.docNumber.value = val,
                        ),
                        const SizedBox(height: 12),

                        CustomTextField(
                          label: 'Description',
                          hintText: 'Enter description (optional)',
                          controller: controller.docDescriptionCtrl,
                        ),
                        const SizedBox(height: 20),

                        Obx(() {
                          final isFormValid =
                              controller.selectedDocType.value.isNotEmpty;
                          final hasFile = controller.tempDocFiles.isNotEmpty;
                          final fileCount = controller.tempDocFiles.length;
                          final displayFileName = fileCount == 1
                              ? controller.tempDocFiles.first['name'].toString()
                              : '$fileCount files selected';

                          return GestureDetector(
                            onTap: isFormValid
                                ? () => _showUploadSourceBottomSheet(dialogContext, dialogContext: dialogContext)
                                : null,
                            child: Container(
                              height: 72,
                              decoration: BoxDecoration(
                                color: hasFile
                                    ? const Color(0xFFE8F5E9)
                                    : (isFormValid
                                    ? const Color(0xFFF5F3FF)
                                    : const Color(0xFFF9FAFB)),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: hasFile
                                      ? const Color(0xFF81C784)
                                      : (isFormValid
                                      ? colorScheme.primary.withOpacity(0.3)
                                      : Colors.grey.shade200),
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      hasFile ? Icons.check_circle : Icons.add_circle_outline_outlined,
                                      color: hasFile ? const Color(0xFF2E7D32) : (isFormValid ? colorScheme.primary : Colors.grey),
                                      size: 24,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            hasFile ? 'File Selected' : 'Upload Files',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: hasFile ? const Color(0xFF2E7D32) : (isFormValid ? colorScheme.primary : Colors.grey),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            hasFile
                                                ? displayFileName
                                                : (isFormValid
                                                ? 'Click to select and upload document'
                                                : 'Select document type first'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: hasFile ? const Color(0xFF2E7D32) : (isFormValid ? Colors.black54 : Colors.red.shade400),
                                              fontWeight: (isFormValid || hasFile) ? FontWeight.normal : FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                controller.tempDocFiles.clear();
                                Navigator.of(dialogContext).pop();
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.grey.shade300),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17),
                                ),
                                foregroundColor: Colors.grey.shade700,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              child: const Text(
                                'Close',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ElevatedButton(
                                  onPressed: () async {
                                    if (controller.selectedDocType.value.isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Transaction Document type is required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    if (controller.tempDocFiles.isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Please select a document file to upload first.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    await controller.saveSelectedDocument();
                                    Get.snackbar(
                                      'Success',
                                      'Document added successfully.',
                                      snackPosition: SnackPosition.TOP,
                                      backgroundColor: const Color(0xFFE8F5E9),
                                      colorText: const Color(0xFF2E7D32),
                                      icon: const Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32)),
                                      duration: const Duration(seconds: 2),
                                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: colorScheme.primary,
                                    elevation: 0,
                                    side: BorderSide(color: colorScheme.primary, width: 1.0),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(17),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                  ),
                                  child: const Text(
                                    'Save',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),

                                ElevatedButton(
                                  onPressed: () async {
                                    if (controller.selectedDocType.value.isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Transaction Document type is required.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    if (controller.tempDocFiles.isEmpty) {
                                      showCommonDialog(
                                        title: 'Required Field',
                                        message: 'Please select a document file to upload first.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    await controller.saveSelectedDocument();
                                    Navigator.of(dialogContext).pop();
                                    Get.snackbar(
                                      'Success',
                                      'Document added successfully.',
                                      snackPosition: SnackPosition.TOP,
                                      backgroundColor: const Color(0xFFE8F5E9),
                                      colorText: const Color(0xFF2E7D32),
                                      icon: const Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32)),
                                      duration: const Duration(seconds: 2),
                                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colorScheme.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(17),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                  ),
                                  child: const Text(
                                    'Save & Close',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 2, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total Documents: ',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Obx(() {
                      final total = controller.uploadedDocs.length;
                      return Text(
                        '$total',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      );
                    }),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  controller.selectedDocType.value = '';
                  controller.docNumberCtrl.clear();
                  controller.docNumber.value = '';
                  controller.docDescriptionCtrl.clear();
                  controller.tempDocFiles.clear();

                  _showDocumentFormDialog(context);
                },
                icon: const Icon(Icons.add, size: 12),
                label: const Text(
                  'Add Document',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const Text(
            'Uploaded Files',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),

          Obx(() {
            if (controller.uploadedDocs.isEmpty) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 48),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: const Center(
                  child: Text(
                    'No documents uploaded yet.',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              );
            }

            final Map<String, List<Map<String, dynamic>>> grouped = {};
            for (var doc in controller.uploadedDocs) {
              final cat = doc['category']?.toString() ?? 'Other';
              grouped.putIfAbsent(cat, () => []).add(doc);
            }

            return Column(
              children: grouped.entries.map((entry) {
                final cat = entry.key;
                final files = entry.value;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF1F3FB),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(11),
                            topRight: Radius.circular(11),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.folder_open,
                                  size: 18,
                                  color: Colors.blue,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  cat,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${files.length} Files',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(12),
                        itemCount: files.length,
                        separatorBuilder: (context, index) =>
                        const Divider(height: 16, color: Color(0xFFF3F4F6)),
                        itemBuilder: (context, idx) {
                          final f = files[idx];
                          final name = f['fileName']?.toString() ?? '';
                          final path = f['filePath']?.toString() ?? '';
                          final size = f['fileSize'] as int? ?? 0;
                          final sizeStr =
                              '${(size / 1024).toStringAsFixed(1)} KB';

                          final cleanPath = path.split('?').first.toLowerCase();
                          final cleanName = name.toLowerCase();
                          final isPdf = cleanPath.endsWith('.pdf') || cleanName.contains('.pdf');
                          final isImage =
                              name.toLowerCase().contains('.png') ||
                                  name.toLowerCase().contains('.jpg') ||
                                  name.toLowerCase().contains('.jpeg') ||
                                  name.toLowerCase().contains('.webp') ||
                                  path.toLowerCase().contains('.png') ||
                                  path.toLowerCase().contains('.jpg') ||
                                  path.toLowerCase().contains('.jpeg') ||
                                  path.toLowerCase().contains('.webp') ||
                                  (path.startsWith('http') && !isPdf);

                          return Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    if (isImage && path.isNotEmpty) {
                                      showImagePreviewDialog(context, path, name);
                                    } else if (isPdf && path.isNotEmpty) {
                                      _showPdfPreview(context, path, name);
                                    }
                                  },
                                  behavior: HitTestBehavior.opaque,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1EEFA),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: isImage
                                            ? ClipRRect(
                                          borderRadius: BorderRadius.circular(6),
                                          child: path.startsWith('http')
                                              ? Image.network(
                                            path,
                                            fit: BoxFit.cover,
                                            errorBuilder: (c, o, s) =>
                                            const Icon(
                                              Icons.broken_image,
                                              size: 20,
                                            ),
                                          )
                                              : Image.file(
                                            File(path),
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                            : Icon(
                                          Icons.insert_drive_file_outlined,
                                          color: colorScheme.primary,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 12),

                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12,
                                                color: Colors.black87,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              sizeStr,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  controller.uploadedDocs.remove(f);
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }

  void _showPdfPreview(BuildContext context, String path, String title) async {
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
        Navigator.pop(context); // Close loading indicator
      }

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: title,
      );
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading indicator
      }
      Get.snackbar(
        'Error',
        'Could not open PDF document: $e',
        snackPosition: SnackPosition.TOP,
      );
    }
  }
}
