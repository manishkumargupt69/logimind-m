import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import '../controllers/cn_form_controller.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';

class DocumentsStep extends StatelessWidget {
  final CnFormController controller;

  const DocumentsStep({super.key, required this.controller});

  // Helper function to download and share a file
  Future<void> _downloadAndShareFile(BuildContext context, String path, String fileName) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      if (path.startsWith('http')) {
        final response = await http.get(Uri.parse(path));
        if (context.mounted) {
          Navigator.of(context).pop();
        }

        if (response.statusCode == 200) {
          final tempDir = await getTemporaryDirectory();
          final tempFile = File('${tempDir.path}/$fileName');
          await tempFile.writeAsBytes(response.bodyBytes);
          await Share.shareXFiles([XFile(tempFile.path)], text: fileName);
        } else {
          SnackbarHelper.showError('Failed to download file from server');
        }
      } else {
        if (context.mounted) {
          Navigator.of(context).pop();
        }
        final file = File(path);
        if (file.existsSync()) {
          await Share.shareXFiles([XFile(path)], text: fileName);
        } else {
          SnackbarHelper.showError('Local file does not exist');
        }
      }
    } catch (e) {
      if (context.mounted) {
        try {
          Navigator.of(context).pop();
        } catch (_) {}
      }
      SnackbarHelper.showError('Error sharing file: $e');
    }
  }

  // Helper function to build the image thumbnail preview (local File or URL)
  Widget _buildImagePreview(String path, double size) {
    if (path.isEmpty) {
      return Container(
        width: size,
        height: size,
        color: Colors.grey[100],
        child: const Icon(Icons.description, color: Colors.grey, size: 28),
      );
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: size,
          height: size,
          color: Colors.grey[200],
          child: const Icon(Icons.broken_image, color: Colors.grey),
        ),
      );
    } else {
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: size,
            height: size,
            color: Colors.grey[200],
            child: const Icon(Icons.broken_image, color: Colors.grey),
          ),
        );
      } else {
        return Container(
          width: size,
          height: size,
          color: Colors.grey[100],
          child: const Icon(Icons.description, color: Colors.grey, size: 28),
        );
      }
    }
  }

  // Helper to build a mini thumbnail preview with a close/delete button overlay
  Widget _buildMiniFilePreview(String path, VoidCallback onDelete) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildImagePreview(path, 60), // Shows 60x60 thumbnail
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCol(
    String title,
    String value, {
    CrossAxisAlignment align = CrossAxisAlignment.start,
    Color? valueColor,
    FontWeight? valueWeight,
  }) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: valueWeight ?? FontWeight.w500,
            color: valueColor ?? Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // 1. Shaded Header Row
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Obx(() => Text(
                  controller.documents.isEmpty
                      ? 'Uploaded Documents'
                      : 'Uploaded Documents (${controller.documents.length})',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                )),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  controller.clearDocumentForm();
                  _showDocumentFormDialog(context, controller);
                },
                icon: const Icon(Icons.add, size: 14),
                label: const Text(
                  'Add Document',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.08),
                  foregroundColor: theme.colorScheme.primary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
                  ),
                ),
              ),
            ],
          ),
        ),

        // 2. Uploaded Documents List
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Obx(() {
              if (controller.documents.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ),
                  child: Text(
                    'No document uploaded yet',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.documents.length,
                itemBuilder: (context, index) {
                  final d = controller.documents[index];
                  final type = (d['transactionDocument'] ?? '').toString();
                  final number = (d['documentNumber'] ?? '').toString();
                  final desc = (d['description'] ?? '').toString();
                  final files = (d['files'] is List)
                      ? (d['files'] as List)
                          .whereType<Map>()
                          .map((m) => m['name']?.toString() ?? '')
                          .where((s) => s.trim().isNotEmpty)
                          .toList()
                      : <String>[];

                  final docFilesList = (d['files'] is List)
                      ? List<Map<String, dynamic>>.from(d['files'] as List)
                      : <Map<String, dynamic>>[];
                  final firstFilePath = docFilesList.isNotEmpty
                      ? docFilesList.first['path']?.toString() ?? ''
                      : '';

                  return Obx(() {
                    final isEditingThis = controller.editingDocumentIndex.value == index;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isEditingThis
                              ? theme.colorScheme.primary
                              : Colors.grey.shade200,
                          width: isEditingThis ? 1.5 : 1.0,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x40091E42), // rgba(9, 30, 66, 0.25)
                            blurRadius: 8,
                            spreadRadius: -2,
                            offset: Offset(0, 4),
                          ),
                          BoxShadow(
                            color: Color(0x14091E42), // rgba(9, 30, 66, 0.08)
                            blurRadius: 0,
                            spreadRadius: 1,
                            offset: Offset(0, 0),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Shaded Card Header
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            color: theme.colorScheme.primary.withValues(alpha: 0.06),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    // Index Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '#${index + 1}',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      type.isNotEmpty ? type : 'Document',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.primary,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    // View Details (Eye Button)
                                    GestureDetector(
                                      onTap: () => _showDocumentDetailsDialog(context, d),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.primary.withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Icon(
                                          Icons.visibility_outlined,
                                          color: theme.colorScheme.primary,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Edit Button
                                    GestureDetector(
                                      onTap: () {
                                        controller.editingDocumentIndex.value = index;
                                        controller.selectedTransactionDocumentId.value = type;
                                        controller.documentNumberController.text = number;
                                        controller.documentDescriptionController.text = desc;
                                        controller.documentFiles.clear();
                                        _showDocumentFormDialog(context, controller, editIndex: index);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Icon(
                                          Icons.edit_outlined,
                                          color: Color(0xFF475569),
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Delete Button
                                    GestureDetector(
                                      onTap: () {
                                        if (isEditingThis) {
                                          controller.clearDocumentForm();
                                        }
                                        controller.removeDocument(index);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEE2E2),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: Color(0xFFDC2626),
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Card Body Content (Image Thumbnail + Grid aligned Details)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _showDocumentDetailsDialog(context, d),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: _buildImagePreview(firstFilePath, 64),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildInfoCol(
                                                'DOCUMENT NUMBER',
                                                number.isNotEmpty ? number : '-',
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: _buildInfoCol(
                                                'FILES COUNT',
                                                '${files.length} file(s)',
                                                align: CrossAxisAlignment.end,
                                                valueColor: theme.colorScheme.primary,
                                                valueWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (desc.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          _buildInfoCol(
                                            'DESCRIPTION',
                                            desc,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  });
                },
              );
            }),
          ),
        ),
      ],
    );
  }

  void _showDocumentFormDialog(BuildContext context, CnFormController controller, {int? editIndex}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEditing = editIndex != null;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: LayoutBuilder(
            builder: (context, dialogConstraints) {
              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                  maxWidth: MediaQuery.of(context).size.width * 0.95,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Premium Header Bar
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
                          Text(
                            isEditing ? 'Edit Document' : 'Add New Document',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              controller.clearDocumentForm();
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 16, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Scrollable form fields area
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Field 1: Transaction Document Type
                            Obx(() => SearchableDropdown<String>(
                              label: 'Transaction Document',
                              hint: 'Select Document Type',
                              value: controller.selectedTransactionDocumentId.value,
                              items: controller.transactionDocumentOptions
                                  .map((e) => SearchableDropdownItem(
                                        value: e['id']?.toString() ?? '',
                                        label: e['value']?.toString() ?? '',
                                      ))
                                  .toList(),
                              onChanged: (id) {
                                controller.selectTransactionDocument(id);
                              },
                            )),
                            const SizedBox(height: 12),

                            // Field 2: Document Number *
                            CustomTextField(
                              controller: controller.documentNumberController,
                              label: 'Document Number',
                              isRequired: true,
                              hintText: 'Enter Document Number',
                            ),
                            const SizedBox(height: 12),

                            // Field 3: Description
                            CustomTextField(
                              controller: controller.documentDescriptionController,
                              label: 'Description',
                              hintText: 'Enter Description (Optional)',
                            ),
                            const SizedBox(height: 16),

                            // File Picker Action (Upload Files Button)
                            Obx(() {
                              final typeSelected = (controller.selectedTransactionDocumentId.value ?? '').isNotEmpty;
                              return AnimatedBuilder(
                                animation: controller.documentNumberController,
                                builder: (context, _) {
                                  final enabled = typeSelected && controller.documentNumberController.text.trim().isNotEmpty;
                                  return ElevatedButton.icon(
                                    onPressed: enabled
                                        ? () => controller.pickDocumentFile(context)
                                        : () {
                                            SnackbarHelper.showWarning(
                                              'Select document type and enter document number first',
                                              title: 'Error',
                                            );
                                          },
                                    icon: const Icon(Icons.upload_file, size: 16),
                                    label: const Text('Upload Files', style: TextStyle(fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: enabled ? colorScheme.primary : Colors.grey.shade300,
                                      foregroundColor: enabled ? Colors.white : Colors.grey.shade500,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  );
                                },
                              );
                            }),
                            const SizedBox(height: 16),

                            // Uploaded Files / Mini Previews Area
                            Obx(() {
                              final editIdx = controller.editingDocumentIndex.value;
                              final existingDoc = (editIdx != null && editIdx >= 0 && editIdx < controller.documents.length)
                                  ? controller.documents[editIdx]
                                  : null;
                              final existingFiles = (existingDoc != null && existingDoc['files'] is List)
                                  ? (existingDoc['files'] as List)
                                  : [];

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'UPLOADED FILES',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  if (controller.documentFiles.isEmpty && existingFiles.isEmpty)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: theme.colorScheme.outlineVariant,
                                        ),
                                      ),
                                      child: Text(
                                        'No files uploaded',
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    )
                                  else
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        // A. Remote files
                                        ...existingFiles.map((f) {
                                          if (f is! Map) return const SizedBox.shrink();
                                          final path = f['path']?.toString() ?? '';
                                          final fileId = f['id']?.toString() ?? '';
                                          final docToUpdate = existingDoc!;
                                          return _buildMiniFilePreview(path, () {
                                            if (fileId.isNotEmpty && path.startsWith('http')) {
                                              controller.deleteAttachment(fileId);
                                            }
                                            final filesList = List<Map<String, dynamic>>.from(docToUpdate['files']);
                                            filesList.remove(f);
                                            docToUpdate['files'] = filesList;
                                            controller.update();
                                            controller.documents.refresh();
                                          });
                                        }),
                                        // B. Local files
                                        ...controller.documentFiles.map(
                                          (f) => _buildMiniFilePreview(f.path, () {
                                            controller.documentFiles.remove(f);
                                          }),
                                        ),
                                      ],
                                    ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ),

                    // Dialog Footer buttons
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              controller.clearDocumentForm();
                              Navigator.pop(context);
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
                          Obx(() {
                            final okType = (controller.selectedTransactionDocumentId.value ?? '').isNotEmpty;
                            final editIdx = controller.editingDocumentIndex.value;
                            final existingDoc = (editIdx != null && editIdx >= 0 && editIdx < controller.documents.length)
                                ? controller.documents[editIdx]
                                : null;
                            final existingFiles = (existingDoc != null && existingDoc['files'] is List)
                                ? (existingDoc['files'] as List)
                                : [];

                            final okFiles = controller.documentFiles.isNotEmpty || existingFiles.isNotEmpty;

                            return AnimatedBuilder(
                              animation: controller.documentNumberController,
                              builder: (context, _) {
                                final okNo = controller.documentNumberController.text.trim().isNotEmpty;
                                final canSave = okType && okNo && okFiles;

                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Save Button (adds/updates item, clears form, dialog stays open)
                                    ElevatedButton(
                                      onPressed: canSave
                                          ? () {
                                              final wasEditing = isEditing;
                                              controller.addDocument();
                                              SnackbarHelper.showSuccess(
                                                wasEditing ? 'Document updated successfully.' : 'Document added successfully.',
                                              );
                                            }
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: colorScheme.primary,
                                        elevation: 0,
                                        side: canSave ? BorderSide(color: colorScheme.primary, width: 1.0) : BorderSide(color: Colors.grey.shade300),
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

                                    // Save & Close Button (adds/updates item, closes dialog)
                                    ElevatedButton(
                                      onPressed: canSave
                                          ? () {
                                              final wasEditing = isEditing;
                                              controller.addDocument();
                                              Navigator.pop(context); // Close the dialog
                                              SnackbarHelper.showSuccess(
                                                wasEditing ? 'Document updated successfully.' : 'Document added successfully.',
                                              );
                                            }
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: colorScheme.primary,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(17),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 14),
                                      ),
                                      child: Text(
                                        isEditing ? 'Update & Close' : 'Save & Close',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showDocumentDetailsDialog(BuildContext context, Map<String, dynamic> doc) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final docId = doc['id']?.toString() ?? '';

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: LayoutBuilder(
            builder: (context, dialogConstraints) {
              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                  maxWidth: MediaQuery.of(context).size.width * 0.95,
                ),
                child: Obx(() {
                  // Fetch the reactive up-to-date document from Getx state
                  final currentDoc = controller.documents.firstWhereOrNull((d) => d['id']?.toString() == docId) ?? doc;
                  final type = (currentDoc['transactionDocument'] ?? '').toString();
                  final number = (currentDoc['documentNumber'] ?? '').toString();
                  final desc = (currentDoc['description'] ?? '').toString();

                  final docFilesList = (currentDoc['files'] is List)
                      ? List<Map<String, dynamic>>.from(currentDoc['files'] as List)
                      : <Map<String, dynamic>>[];

                  if (docFilesList.isEmpty) {
                    // Auto close the dialog if all files of this document are deleted
                    Future.microtask(() => Navigator.of(context).pop());
                    return const SizedBox.shrink();
                  }

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Premium Header Bar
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
                            Expanded(
                              child: Text(
                                type.isNotEmpty ? type : 'Document Details',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, size: 16, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Dialog Body (Scrollable, wrapped in Flexible)
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (number.isNotEmpty) ...[
                                Text(
                                  'DOCUMENT NUMBER',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  number,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (desc.isNotEmpty) ...[
                                Text(
                                  'DESCRIPTION',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  desc,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              Text(
                                'FILES (${docFilesList.length})',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: docFilesList.length,
                                itemBuilder: (ctx, fileIdx) {
                                  final fileItem = docFilesList[fileIdx];
                                  final path = fileItem['path']?.toString() ?? '';
                                  final fileName = fileItem['name']?.toString() ?? 'Unnamed File';
                                  final fileId = fileItem['id']?.toString() ?? '';

                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    clipBehavior: Clip.antiAlias,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        // 1. Large Image Preview (now forms the main Card body)
                                        _buildLargeImagePreview(path, fileName),

                                        // 2. Action Buttons overlay (Download & Delete)
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              // Download/Share Button
                                              _buildCircleActionButton(
                                                icon: Icons.download_rounded,
                                                color: Colors.white,
                                                backgroundColor: Colors.black.withValues(alpha: 0.5),
                                                onTap: () => _downloadAndShareFile(context, path, fileName),
                                              ),
                                              const SizedBox(width: 8),
                                              // Delete Button
                                              _buildCircleActionButton(
                                                icon: Icons.delete_outline_rounded,
                                                color: Colors.white,
                                                backgroundColor: Colors.red.withValues(alpha: 0.8),
                                                onTap: () {
                                                  // A. Call immediate delete API for remote file
                                                  if (fileId.isNotEmpty && path.startsWith('http')) {
                                                    controller.deleteAttachment(fileId);
                                                  }

                                                  // B. If it's a local file, remove it from controller.documentFiles
                                                  if (!path.startsWith('http')) {
                                                    controller.documentFiles.removeWhere((file) => file.path == path);
                                                  }

                                                  // C. Update local documents state
                                                  final filesList = List<Map<String, dynamic>>.from(currentDoc['files']);
                                                  filesList.removeAt(fileIdx);
                                                  currentDoc['files'] = filesList;

                                                  // D. Force controller update and documents refresh to trigger Obx refresh
                                                  controller.update();
                                                  controller.documents.refresh();
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Dialog Footer: Just a close button aligning with others
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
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
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              );
            },
          ),
        );
      },
    );
  }

  // Helper to render large images or fallbacks inside the Dialog
  Widget _buildLargeImagePreview(String path, String fileName) {
    final isImage = path.toLowerCase().endsWith('.jpg') ||
        path.toLowerCase().endsWith('.jpeg') ||
        path.toLowerCase().endsWith('.png') ||
        path.toLowerCase().endsWith('.webp') ||
        path.startsWith('http'); // Fallback for GCS URLs
    if (!isImage && path.isNotEmpty) {
      return Container(
        width: double.infinity,
        height: 150,
        color: Colors.grey[100],
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.insert_drive_file, size: 48, color: Colors.blue),
              const SizedBox(height: 8),
              Text(fileName, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        width: double.infinity,
        height: 250,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const SizedBox(
            height: 250,
            child: Center(child: CircularProgressIndicator()),
          );
        },
        errorBuilder: (context, error, stackTrace) => Container(
          width: double.infinity,
          height: 150,
          color: Colors.grey[200],
          child: const Center(
            child: Icon(Icons.broken_image, color: Colors.grey, size: 36),
          ),
        ),
      );
    } else {
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: double.infinity,
          height: 250,
          fit: BoxFit.contain,
        );
      } else {
        return Container(
          width: double.infinity,
          height: 150,
          color: Colors.grey[100],
          child: const Center(
            child: Icon(Icons.description, color: Colors.grey, size: 36),
          ),
        );
      }
    }
  }

  // Helper to build circular overlay action buttons
  Widget _buildCircleActionButton({
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }
}
