import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:transportation/core/utils/camera/camera_service.dart';
import 'package:transportation/core/utils/permissions/permission_handler.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import '../../controllers/trip_execution_detail_controller.dart';
import '../../models/trip_execution_detail_model.dart';

class TripUploadPodDialog extends StatefulWidget {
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
  State<TripUploadPodDialog> createState() => _TripUploadPodDialogState();
}

class _TripUploadPodDialogState extends State<TripUploadPodDialog> {
  // Form controllers
  final TextEditingController _remarksController = TextEditingController();
  final TextEditingController _docNumberController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  // Form values
  bool _podOk = true;
  String? _selectedDocTypeId;
  String? _selectedDocTypeCode;
  bool _docTypeTouched = false;

  // Document types
  bool _isLoadingDocTypes = true;
  List<Map<String, dynamic>> _docTypes = [];

  // Files
  final List<File> _selectedFiles = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadDocumentTypes();
  }

  @override
  void dispose() {
    _remarksController.dispose();
    _docNumberController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadDocumentTypes() async {
    setState(() => _isLoadingDocTypes = true);
    final list = await widget.controller.fetchDocumentTypes();
    if (!mounted) return;

    setState(() {
      _docTypes = list;
      _isLoadingDocTypes = false;

      // Auto-select 'POD' if available or if single item
      if (_docTypes.isNotEmpty && _selectedDocTypeId == null) {
        Map<String, dynamic>? defaultDoc;
        for (final item in _docTypes) {
          final code = item['code']?.toString().toUpperCase();
          final name = item['name']?.toString().toUpperCase();
          if (code == 'POD' || name == 'POD') {
            defaultDoc = item;
            break;
          }
        }
        defaultDoc ??= _docTypes.length == 1 ? _docTypes.first : null;

        if (defaultDoc != null) {
          _selectedDocTypeId = defaultDoc['id']?.toString();
          _selectedDocTypeCode =
              defaultDoc['code']?.toString() ?? defaultDoc['name']?.toString() ?? 'POD';
        }
      }
    });
  }

  void _showUploadSourceSheet() {
    setState(() => _docTypeTouched = true);

    if (_selectedDocTypeId == null || _selectedDocTypeId!.trim().isEmpty) {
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Upload Files',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 16, color: Colors.black87),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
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
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFF8FAFC),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.photo_camera_rounded,
                            size: 36,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Camera',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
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
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFF8FAFC),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.file_present_rounded,
                            size: 36,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Files / Gallery',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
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
      if (!await AppPermissionHandler().requestCameraPermission()) return;
      if (!mounted) return;
      final file = await CameraService.openCustomCamera(context);
      if (file != null) {
        setState(() {
          _selectedFiles.add(file);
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

  Future<void> _submitPod() async {
    setState(() => _docTypeTouched = true);

    if (_selectedDocTypeId == null || _selectedDocTypeId!.trim().isEmpty) {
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

    final cnId = widget.consignment.effectiveCnId;
    if (cnId.trim().isEmpty) {
      SnackbarHelper.showError('Consignment ID not found.', title: 'Error');
      return;
    }

    setState(() => _isSubmitting = true);

    final success = await widget.controller.submitPodStatus(
      cnId: cnId,
      cnNumber: widget.consignment.cnNumber,
      podOk: _podOk,
      remarks: _remarksController.text.trim(),
      documentTypeId: _selectedDocTypeId!,
      documentTypeCode: _selectedDocTypeCode ?? 'POD',
      documentNumber: _docNumberController.text.trim(),
      description: _descriptionController.text.trim(),
      files: _selectedFiles,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      Navigator.of(context).pop(true);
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
              'Cancel',
              style: TextStyle(
                color: Color(0xFF475569),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submitPod,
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
                        'Submit',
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
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;

    return CommonFormDialog(
      title: 'Upload POD',
      badgeWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'CN: ${widget.consignment.cnNumber}',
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
                hintText: 'Enter remarks (optional)...',
                maxLines: 2,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ── Section 2: POD Documents * ─────────────────────────
        Row(
          children: const [
            Text(
              'POD Documents',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            SizedBox(width: 4),
            Text(
              '*',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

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
                children: const [
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: Color(0xFF64748B),
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Upload Document Details',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.attach_file, size: 16, color: Color(0xFF94A3B8)),
                ],
              ),
              const SizedBox(height: 12),

              // Transaction Document Dropdown
              SearchableDropdown<String>(
                label: 'Transaction Document *',
                hint: 'Select document type',
                isRequired: true,
                isLoading: _isLoadingDocTypes,
                value: _selectedDocTypeId,
                items: _docTypes.map((item) {
                  final id = (item['id'] ?? '').toString();
                  final name = (item['name'] ?? item['code'] ?? 'POD').toString();
                  return SearchableDropdownItem<String>(value: id, label: name);
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedDocTypeId = val;
                    final matched = _docTypes.cast<Map<String, dynamic>?>().firstWhere(
                          (d) => d?['id']?.toString() == val,
                          orElse: () => null,
                        );
                    _selectedDocTypeCode =
                        matched?['code']?.toString() ?? matched?['name']?.toString() ?? 'POD';
                  });
                },
              ),
              if (_docTypeTouched && (_selectedDocTypeId == null || _selectedDocTypeId!.isEmpty)) ...[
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
                    border: Border.all(
                      color: const Color(0xFFBFDBFE),
                    ),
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
                            _selectedDocTypeId == null
                                ? 'Select document type first'
                                : 'Tap to choose camera or files',
                            style: TextStyle(
                              fontSize: 11,
                              color: _selectedDocTypeId == null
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

        // ── Section 3: Uploaded Files preview ──────────────────
        if (_selectedFiles.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text(
            'Uploaded Files',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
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
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: isImg
                        ? Image.file(file, width: 40, height: 40, fit: BoxFit.cover)
                        : Container(
                            width: 40,
                            height: 40,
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
