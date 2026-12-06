import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/dialogs/image_preview_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';

/// Standard reusable POD Upload Dialog used across CN Management and Trip Execution.
class CommonUploadPodDialog extends StatefulWidget {
  final String cnId;
  final String cnNumber;
  final String title;
  final String subtitle;
  final Future<List<Map<String, dynamic>>> Function()? fetchExistingAttachments;
  final Future<({bool isSuccess, String message})> Function({
    required String cnId,
    required String cnNumber,
    required bool podOk,
    required String remarks,
    required String documentType,
    required String documentNumber,
    required String description,
    required List<File> files,
  }) onSave;
  final VoidCallback? onSuccess;

  const CommonUploadPodDialog({
    super.key,
    required this.cnId,
    required this.cnNumber,
    this.title = 'Upload POD',
    this.subtitle = 'Select a Consignment Note to view saved POD documents and upload new documents.',
    this.fetchExistingAttachments,
    required this.onSave,
    this.onSuccess,
  });

  @override
  State<CommonUploadPodDialog> createState() => _CommonUploadPodDialogState();
}

class _CommonUploadPodDialogState extends State<CommonUploadPodDialog> {
  // Form controllers
  final TextEditingController _remarksController = TextEditingController();
  final TextEditingController _docNumberController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  // Form values
  bool _podOk = true;
  String? _selectedDocType;
  bool _docTypeTouched = false;

  // Existing attachments fetched from API
  bool _isLoadingExisting = false;
  List<Map<String, dynamic>> _existingAttachments = [];

  // Newly selected files to upload
  final List<File> _selectedFiles = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadExistingAttachments();
  }

  @override
  void dispose() {
    _remarksController.dispose();
    _docNumberController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingAttachments() async {
    if (widget.fetchExistingAttachments == null) return;
    setState(() => _isLoadingExisting = true);
    try {
      final list = await widget.fetchExistingAttachments!();
      if (!mounted) return;
      _existingAttachments = list;
    } catch (e) {
      debugPrint('CommonUploadPodDialog: error loading existing attachments: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingExisting = false);
      }
    }
  }

  void _showUploadSourceSheet() {
    setState(() => _docTypeTouched = true);

    if (_selectedDocType == null || _selectedDocType!.trim().isEmpty) {
      SnackbarHelper.showWarning(
        'Please select Transaction Document type first.',
        title: 'Document Type Required',
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Upload Source',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickFromCamera();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.camera_alt_rounded, size: 36, color: Color(0xFF16A34A)),
                          SizedBox(height: 8),
                          Text(
                            'Camera',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF15803D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickFromFiles();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.folder_open_rounded, size: 36, color: Color(0xFF2563EB)),
                          SizedBox(height: 8),
                          Text(
                            'Files / Gallery',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFromCamera() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (picked != null) {
        setState(() {
          _selectedFiles.add(File(picked.path));
        });
      }
    } catch (e) {
      debugPrint('Camera capture error: $e');
      SnackbarHelper.showError('Failed to capture photo: $e');
    }
  }

  Future<void> _pickFromFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (result != null && result.files.isNotEmpty) {
        final newFiles = result.files
            .where((f) => f.path != null)
            .map((f) => File(f.path!))
            .toList();
        setState(() {
          _selectedFiles.addAll(newFiles);
        });
      }
    } catch (e) {
      debugPrint('File pick error: $e');
      SnackbarHelper.showError('Failed to pick file: $e');
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  void _clearDocumentFields() {
    setState(() {
      _docNumberController.clear();
      _descriptionController.clear();
      _selectedFiles.clear();
    });
  }

  Future<void> _handleSubmit() async {
    setState(() => _docTypeTouched = true);

    if (_selectedDocType == null || _selectedDocType!.trim().isEmpty) {
      SnackbarHelper.showWarning(
        'Transaction Document type is required.',
        title: 'Validation Error',
      );
      return;
    }

    if (_docNumberController.text.trim().isEmpty) {
      SnackbarHelper.showWarning(
        'Document Number is required.',
        title: 'Validation Error',
      );
      return;
    }

    if (_selectedFiles.isEmpty) {
      SnackbarHelper.showWarning(
        'Document upload is mandatory in both OK and NOT OK conditions.',
        title: 'File Required',
      );
      return;
    }

    final cnId = widget.cnId.trim();
    if (cnId.isEmpty) {
      SnackbarHelper.showError('Consignment ID not found.', title: 'Error');
      return;
    }

    setState(() => _isSubmitting = true);

    final cleanCnNo = widget.cnNumber.replaceAll('#', '').trim();
    final result = await widget.onSave(
      cnId: cnId,
      cnNumber: cleanCnNo,
      podOk: _podOk,
      remarks: _remarksController.text.trim(),
      documentType: _selectedDocType ?? 'POD',
      documentNumber: _docNumberController.text.trim(),
      description: _descriptionController.text.trim(),
      files: _selectedFiles,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.isSuccess) {
      SnackbarHelper.showSuccess(result.message);
      Navigator.of(context).pop(true);
      widget.onSuccess?.call();
    } else {
      SnackbarHelper.showError(result.message);
    }
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton(
            onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFCBD5E1)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              'Close',
              style: TextStyle(
                color: Color(0xFF475569),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFBBF24),
              foregroundColor: const Color(0xFF1E293B),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF1E293B),
                    ),
                  )
                : const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 16, color: Color(0xFF1E293B)),
                      SizedBox(width: 6),
                      Text(
                        'Save POD',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cleanCnNo = widget.cnNumber.replaceAll('#', '').trim();
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;

    return CommonFormDialog(
      title: widget.title,
      badgeWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'CN No: $cleanCnNo',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      maxHeight: screenH * 0.94,
      maxWidth: screenW.clamp(320.0, 720.0),
      headerColor: const Color(0xFF385386),
      showCloseIcon: true,
      onClose: () => Navigator.of(context).pop(),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      showFooter: true,
      customFooter: _buildFooter(),
      topContent: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: const Color(0xFFF1F5F9),
        child: Text(
          widget.subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
          ),
        ),
      ),
      children: [
        // ── Row 1: POD Status & Remarks ────────────────────────
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'POD Status:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: _podOk,
                    activeThumbColor: const Color(0xFF2563EB),
                    onChanged: (val) {
                      setState(() => _podOk = val);
                    },
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _podOk ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: _podOk ? const Color(0xFFA7F3D0) : const Color(0xFFFECACA),
                      ),
                    ),
                    child: Text(
                      _podOk ? 'OK' : 'NOT OK',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _podOk ? const Color(0xFF047857) : const Color(0xFFDC2626),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              CustomTextField(
                label: 'Remarks',
                controller: _remarksController,
                hintText: 'Enter Remarks',
                maxLines: 2,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ── Section 2: Documents ────────────────────────────────
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Documents',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xFFF97316)),
                    tooltip: 'Clear fields',
                    onPressed: _clearDocumentFields,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Lazy Mockup Searchable Dropdown for Transaction Document
              LazyMockupSearchableDropdown<String>(
                label: 'Transaction Document *',
                hint: 'Select document type',
                isRequired: true,
                endpoint: Endpoints.searchDocumentType(),
                payload: const {
                  "sortBy": "category",
                  "sortOrder": "asc",
                  "filters": {
                    "documentType": {
                      "codeValue": {"equals": "CN"}
                    }
                  }
                },
                optionLabel: 'label',
                optionValue: 'value',
                labelField: 'category',
                value: _selectedDocType,
                responseTransform: (res) {
                  final list = <Map<String, dynamic>>[];
                  final records = (res is Map && res['data'] is Map && res['data']['data'] is List)
                      ? res['data']['data'] as List
                      : [];
                  for (final rec in records) {
                    if (rec is Map && rec['category'] is List) {
                      for (final cat in rec['category']) {
                        final trimmed = cat.toString().trim();
                        if (trimmed.isNotEmpty) {
                          list.add({
                            'label': trimmed,
                            'value': trimmed,
                            'category': trimmed,
                            'id': rec['id'],
                            'documentTypeId': rec['documentTypeId'],
                          });
                        }
                      }
                    }
                  }
                  return list;
                },
                onChanged: (val) {
                  setState(() {
                    _selectedDocType = val;
                  });
                },
              ),
              if (_docTypeTouched && (_selectedDocType == null || _selectedDocType!.isEmpty)) ...[
                const SizedBox(height: 4),
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Text(
                    'Document type is required',
                    style: TextStyle(fontSize: 11, color: Colors.red),
                  ),
                ),
              ],

              const SizedBox(height: 12),

              CustomTextField(
                label: 'Document Number *',
                controller: _docNumberController,
                hintText: 'Enter document number',
              ),

              const SizedBox(height: 12),

              CustomTextField(
                label: 'Description',
                controller: _descriptionController,
                hintText: 'Enter description (optional)',
              ),

              const SizedBox(height: 14),

              // Upload Files Button
              InkWell(
                onTap: _showUploadSourceSheet,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Color(0xFF2563EB),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add, size: 16, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Upload Files',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          Text(
                            _selectedDocType == null
                                ? 'Select document type first'
                                : 'Tap to choose camera or files',
                            style: TextStyle(
                              fontSize: 11,
                              color: _selectedDocType == null
                                  ? Colors.red.shade400
                                  : const Color(0xFF64748B),
                            ),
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

        // ── Section 3: Existing & Uploaded Files ─────────────────
        if (_isLoadingExisting) ...[
          const SizedBox(height: 16),
          const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ] else if (_existingAttachments.isNotEmpty || _selectedFiles.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              const Text(
                'Uploaded Files',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_existingAttachments.length + _selectedFiles.length} file${(_existingAttachments.length + _selectedFiles.length) > 1 ? 's' : ''}',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Existing attachments
          ..._existingAttachments.map((att) {
            final docType = (att['documentType'] ?? '').toString().trim();
            final docNum = (att['documentNumber'] ?? '').toString();
            final url = (att['attachmentUrl'] ?? att['url'] ?? att['signedUrl'] ?? '').toString();
            final isImg = url.toLowerCase().contains('.jpg') ||
                url.toLowerCase().contains('.jpeg') ||
                url.toLowerCase().contains('.png') ||
                url.contains('image');

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: url.isNotEmpty
                        ? () => showImagePreviewDialog(context, url, docNum.isNotEmpty ? docNum : docType)
                        : null,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: isImg && url.isNotEmpty
                          ? Image.network(
                              url,
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.image_not_supported_outlined,
                                size: 24,
                                color: Color(0xFF94A3B8),
                              ),
                            )
                          : Container(
                              width: 44,
                              height: 44,
                              color: const Color(0xFFFEE2E2),
                              child: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 24),
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.folder_outlined, size: 14, color: Color(0xFF64748B)),
                            const SizedBox(width: 4),
                            Text(
                              docType.isNotEmpty ? docType : 'Document',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            if (docNum.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Text(
                                '(#$docNum)',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Saved document',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF10B981),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          // Newly selected files to upload
          ..._selectedFiles.asMap().entries.map((entry) {
            final idx = entry.key;
            final file = entry.value;
            final filename = file.path.split(Platform.pathSeparator).last;
            final size = file.existsSync() ? file.lengthSync() : 0;
            final isImg = filename.toLowerCase().endsWith('.jpg') ||
                filename.toLowerCase().endsWith('.jpeg') ||
                filename.toLowerCase().endsWith('.png');

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: isImg
                        ? Image.file(file, width: 44, height: 44, fit: BoxFit.cover)
                        : Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.picture_as_pdf,
                              color: Colors.red,
                              size: 24,
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          filename,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatFileSize(size),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18, color: Colors.red),
                    onPressed: () {
                      setState(() => _selectedFiles.removeAt(idx));
                    },
                  ),
                ],
              ),
            );
          }),
        ],

        const SizedBox(height: 10),
        Text(
          'Document upload is mandatory in both OK and NOT OK conditions.',
          style: TextStyle(
            fontSize: 11,
            fontStyle: FontStyle.italic,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}
