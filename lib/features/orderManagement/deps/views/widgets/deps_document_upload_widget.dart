import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/utils/camera/camera_service.dart';
import '../../../../../core/utils/permissions/permission_handler.dart';
import '../../../../../core/utils/snackbar_helper.dart';
import '../../../../../core/widgets/dropdowns/searchable_dropdown.dart';
import '../../../../../core/widgets/inputs/custom_text_field.dart';
import '../../../../../core/widgets/media/custom_gallery.dart';
import '../../controllers/deps_controller.dart';
import 'deps_document_preview_helper.dart';

class DepsDocumentUploadWidget extends StatefulWidget {
  final List<Map<String, dynamic>> attachmentsList;
  final ValueChanged<List<Map<String, dynamic>>>? onChanged;

  const DepsDocumentUploadWidget({
    super.key,
    required this.attachmentsList,
    this.onChanged,
  });

  @override
  State<DepsDocumentUploadWidget> createState() => _DepsDocumentUploadWidgetState();
}

class _DepsDocumentUploadWidgetState extends State<DepsDocumentUploadWidget> {
  String? _selectedTransactionDoc;
  List<String> _transactionDocCategories = [
    "Customer Claim Document",
    "Damage Report",
    "Incident Photo",
    "Insurance Document",
    "Investigation Report",
    "Other",
    "Proof of Delivery",
    "Recovery / Settlement Proof",
  ];
  bool _isLoadingDocTypes = false;

  final TextEditingController _docNumberController = TextEditingController();
  final TextEditingController _docDescriptionController = TextEditingController();
  final List<File> _selectedFiles = [];

  @override
  void initState() {
    super.initState();
    _fetchDocumentTypes();
  }

  @override
  void dispose() {
    _docNumberController.dispose();
    _docDescriptionController.dispose();
    super.dispose();
  }

  Future<void> _fetchDocumentTypes() async {
    if (Get.isRegistered<DepsController>()) {
      try {
        setState(() => _isLoadingDocTypes = true);
        final controller = Get.find<DepsController>();
        await controller.fetchDocumentTypes();
        if (mounted && controller.documentTypeCategories.isNotEmpty) {
          setState(() {
            _transactionDocCategories = controller.documentTypeCategories.toList();
          });
        }
      } catch (e) {
        debugPrint('Error loading DEPS document types: $e');
      } finally {
        if (mounted) {
          setState(() => _isLoadingDocTypes = false);
        }
      }
    }
  }

  void _showUploadSourceBottomSheet(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      backgroundColor: theme.colorScheme.surface,
      builder: (bottomSheetCtx) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'select_attachment_source'.tr,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Camera
                  GestureDetector(
                    onTap: () async {
                      Navigator.pop(bottomSheetCtx);
                      if (await AppPermissionHandler().requestCameraPermission()) {
                        if (context.mounted) {
                          final file = await CameraService.openCustomCamera(context);
                          if (file != null && mounted) {
                            setState(() {
                              _selectedFiles.add(file);
                            });
                          }
                        }
                      }
                    },
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.colorScheme.outlineVariant),
                        borderRadius: BorderRadius.circular(12),
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo_camera, size: 28, color: theme.primaryColor),
                          const SizedBox(height: 6),
                          Text(
                            'camera_label'.tr,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Gallery
                  GestureDetector(
                    onTap: () async {
                      Navigator.pop(bottomSheetCtx);
                      if (await AppPermissionHandler().requestGalleryPermission()) {
                        if (context.mounted) {
                          final file = await CustomGalleryService.open(context);
                          if (file != null && mounted) {
                            setState(() {
                              _selectedFiles.add(file);
                            });
                          }
                        }
                      }
                    },
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.colorScheme.outlineVariant),
                        borderRadius: BorderRadius.circular(12),
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo_library, size: 28, color: theme.primaryColor),
                          const SizedBox(height: 6),
                          Text(
                            'gallery_label'.tr,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Files
                  GestureDetector(
                    onTap: () async {
                      Navigator.pop(bottomSheetCtx);
                      try {
                        final result = await FilePicker.platform.pickFiles(
                          allowMultiple: true,
                          type: FileType.custom,
                          allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
                        );
                        if (result != null && result.files.isNotEmpty && mounted) {
                          final pickedFiles = result.files
                              .where((f) => f.path != null && f.path!.isNotEmpty)
                              .map((f) => File(f.path!))
                              .toList();
                          if (pickedFiles.isNotEmpty) {
                            setState(() {
                              _selectedFiles.addAll(pickedFiles);
                            });
                          }
                        }
                      } catch (e) {
                        debugPrint('File picker error: $e');
                      }
                    },
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.colorScheme.outlineVariant),
                        borderRadius: BorderRadius.circular(12),
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.folder_open, size: 28, color: theme.primaryColor),
                          const SizedBox(height: 6),
                          Text(
                            'files_label'.tr,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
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
  void _addAttachment() {
    if (_selectedTransactionDoc == null || _selectedTransactionDoc!.isEmpty) {
      SnackbarHelper.showError('Please select a Transaction Document category', title: "Error");
      return;
    }
    final docNumber = _docNumberController.text.trim();
    if (docNumber.isEmpty) {
      SnackbarHelper.showError('Please enter Document Number', title: "Error");
      return;
    }
    if (_selectedFiles.isEmpty) {
      SnackbarHelper.showError('Please select or upload at least one document file', title: "Error");
      return;
    }

    final description = _docDescriptionController.text.trim();

    setState(() {
      for (final file in _selectedFiles) {
        final fileName = file.path.split(RegExp(r'[/\\]')).last;
        widget.attachmentsList.add({
          'transactionDocument': _selectedTransactionDoc,
          'documentNumber': docNumber,
          'description': description,
          'file': file,
          'filePath': file.path,
          'fileName': fileName,
        });
      }

      _selectedTransactionDoc = null;
      _docNumberController.clear();
      _docDescriptionController.clear();
      _selectedFiles.clear();
    });

    widget.onChanged?.call(widget.attachmentsList);
    SnackbarHelper.showSuccess('Attachment(s) added successfully', title: "Success");
  }

  String _getFileSizeString(File file) {
    try {
      if (file.existsSync()) {
        final bytes = file.lengthSync();
        if (bytes < 1024) {
          return '$bytes B';
        } else if (bytes < 1024 * 1024) {
          return '${(bytes / 1024).toStringAsFixed(1)} KB';
        } else {
          return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
        }
      }
    } catch (e) {
      debugPrint('Error reading file length: $e');
    }
    return '0 KB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Transaction Document Dropdown
        SearchableDropdown<String>(
          label: 'transaction_document'.tr,
          hint: 'Select Document Category',
          value: _selectedTransactionDoc,
          isLoading: _isLoadingDocTypes,
          isRequired: true,
          items: _transactionDocCategories
              .map((cat) => SearchableDropdownItem(value: cat, label: cat))
              .toList(),
          onChanged: (val) {
            setState(() => _selectedTransactionDoc = val);
          },
        ),
        const SizedBox(height: 10),

        // 2. Document Number (Mandatory)
        CustomTextField(
          label: 'document_number'.tr,
          hintText: 'Enter Document Number',
          isRequired: true,
          controller: _docNumberController,
        ),
        const SizedBox(height: 10),

        // 3. Description
        CustomTextField(
          label: 'description_label'.tr,
          hintText: 'Enter Description (Optional)',
          controller: _docDescriptionController,
        ),
        const SizedBox(height: 10),

        // 4. File Selection / Upload Action Container
        Text(
          'document_files'.tr,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: theme.primaryColor,
          ),
        ),
        const SizedBox(height: 4),
        if (_selectedFiles.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.green.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Selected Files (${_selectedFiles.length})',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade800,
                      ),
                    ),
                    InkWell(
                      onTap: () => _showUploadSourceBottomSheet(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: Row(
                          children: [
                            Icon(Icons.add_circle_outline, size: 14, color: theme.primaryColor),
                            const SizedBox(width: 4),
                            Text(
                              'Add More',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: theme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _selectedFiles.length,
                  separatorBuilder: (ctx, i) => const SizedBox(height: 6),
                  itemBuilder: (context, idx) {
                    final f = _selectedFiles[idx];
                    final fileName = f.path.split(RegExp(r'[/\\]')).last;
                    final isImage = f.path.toLowerCase().endsWith('.jpg') ||
                        f.path.toLowerCase().endsWith('.jpeg') ||
                        f.path.toLowerCase().endsWith('.png');

                    return Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: isImage
                              ? Image.file(
                                  f,
                                  width: 34,
                                  height: 34,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 34,
                                  height: 34,
                                  color: theme.primaryColor.withValues(alpha: 0.15),
                                  child: Icon(
                                    Icons.insert_drive_file,
                                    size: 18,
                                    color: theme.primaryColor,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fileName,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                _getFileSizeString(f),
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red, size: 18),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {
                            setState(() {
                              _selectedFiles.removeAt(idx);
                            });
                          },
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          )
        else
          InkWell(
            onTap: () => _showUploadSourceBottomSheet(context),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: theme.primaryColor.withValues(alpha: 0.3),
                  style: BorderStyle.solid,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    color: theme.primaryColor,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Upload Document File(s)',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: theme.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap to select multiple from Camera, Gallery or Files',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),

        // 5. Add Attachment Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _addAttachment,
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            icon: const Icon(Icons.add, size: 18),
            label: Text(
              'attach_document'.tr,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 6. List of Added Attachments
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${'attached_documents'.tr} (${widget.attachmentsList.length})',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        if (widget.attachmentsList.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Text(
              'no_attached_documents'.tr,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.attachmentsList.length,
            separatorBuilder: (ctx, i) => const SizedBox(height: 8),
            itemBuilder: (ctx, index) {
              final item = widget.attachmentsList[index];
              final docType = item['transactionDocument'] ?? item['documentType'] ?? 'Attachment';
              final docNum = item['documentNumber'] ?? '';
              final desc = item['description'] ?? '';
              final fileName = item['fileName'] ?? item['name'] ?? '';
              final fileObj = item['file'] as File?;

              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade900 : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => DepsDocumentPreviewHelper.openDocument(context, item),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: fileObj != null &&
                                (fileObj.path.toLowerCase().endsWith('.jpg') ||
                                    fileObj.path.toLowerCase().endsWith('.jpeg') ||
                                    fileObj.path.toLowerCase().endsWith('.png'))
                            ? Image.file(
                                fileObj,
                                width: 40,
                                height: 40,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                width: 40,
                                height: 40,
                                color: theme.primaryColor.withValues(alpha: 0.1),
                                child: Icon(
                                  Icons.description,
                                  size: 20,
                                  color: theme.primaryColor,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () => DepsDocumentPreviewHelper.openDocument(context, item),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              docType,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (docNum.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Doc No: $docNum',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            if (desc.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Desc: $desc',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                            if (fileName.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'File: $fileName',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: theme.primaryColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                      onPressed: () {
                        setState(() {
                          widget.attachmentsList.removeAt(index);
                        });
                        widget.onChanged?.call(widget.attachmentsList);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
