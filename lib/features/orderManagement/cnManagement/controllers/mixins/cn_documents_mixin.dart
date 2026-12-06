import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/enums/form_type.dart';

mixin CnDocumentsMixin on GetxController {
  ApiService get _apiService => Get.find<ApiService>();

  final documents = <Map<String, dynamic>>[].obs;
  final documentsToDelete = <String>[].obs;
  final isLoadingTransactionDocuments = false.obs;
  final transactionDocumentOptions = <Map<String, dynamic>>[].obs;
  final selectedTransactionDocumentId = RxnString();
  final documentNumberController = TextEditingController();
  final documentDescriptionController = TextEditingController();
  final documentFiles = <File>[].obs;
  final editingDocumentIndex = RxnInt(); // Track the currently edited document index

  Future<void> fetchTransactionDocuments() async {
    if (isLoadingTransactionDocuments.value) return;
    try {
      isLoadingTransactionDocuments.value = true;

      // Determine the docType filter value dynamically (CN vs BR)
      String docTypeCode = 'CN';
      try {
        final dynamic ctrl = this;
        if (ctrl.formType.value == FormType.bookingRequest) {
          docTypeCode = 'BR';
        }
      } catch (_) {}

      final uri = Endpoints.searchDocumentType();
      final body = {
        'sortBy': 'createdAt',
        'sortOrder': 'desc',
        'filters': {
          'documentType': {
            'codeValue': {'equals': docTypeCode},
          },
        },
      };

      final response = await _apiService.postJson(uri, body);

      final raw = (response?['data']?['data'] as List?) ?? const [];
      final options = <Map<String, dynamic>>[];
      for (final doc in raw.whereType<Map>()) {
        final categories = doc['category'];

        List<dynamic> catList = [];
        if (categories is List) {
          catList = categories;
        } else if (categories is String) {
          final trimmed = categories.trim();
          if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
            try {
              final decoded = jsonDecode(trimmed);
              if (decoded is List) {
                catList = decoded;
              }
            } catch (_) {
              catList = trimmed
                  .substring(1, trimmed.length - 1)
                  .split(',')
                  .map((e) => e.replaceAll('"', '').replaceAll("'", "").trim())
                  .toList();
            }
          } else if (trimmed.contains(',')) {
            catList = trimmed.split(',').map((e) => e.trim()).toList();
          } else if (trimmed.isNotEmpty) {
            catList = [trimmed];
          }
        }

        for (final cat in catList) {
          final value = cat?.toString().trim() ?? '';
          if (value.isNotEmpty) {
            // Deduplicate option entries
            if (!options.any((e) => e['id'] == value)) {
              options.add({'id': value, 'value': value});
            }
          }
        }
      }

      if (options.isNotEmpty) {
        transactionDocumentOptions.assignAll(options);
      }
    } finally {
      isLoadingTransactionDocuments.value = false;
      update();
    }
  }

  void selectTransactionDocument(String? id) {
    final v = id?.trim();
    selectedTransactionDocumentId.value = (v == null || v.isEmpty) ? null : v;
    update();
  }

  void clearDocumentForm() {
    selectedTransactionDocumentId.value = null;
    documentNumberController.clear();
    documentDescriptionController.clear();
    documentFiles.clear();
    editingDocumentIndex.value = null;
    update();
  }

  Future<void> pickDocumentFile(BuildContext context) async {
    final docTypeId = selectedTransactionDocumentId.value?.trim() ?? '';
    final docNo = documentNumberController.text.trim();
    if (docTypeId.isEmpty || docNo.isEmpty) {
      SnackbarHelper.showWarning(
        'Select document type and enter document number first',
        title: 'Error',
      );
      return;
    }

    await showModalBottomSheet(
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
                      _pickDocumentFromCamera();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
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
                      _pickDocumentFromFiles();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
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

  Future<void> _pickDocumentFromCamera() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (picked != null) {
        documentFiles.add(File(picked.path));
        update();
      }
    } catch (e) {
      debugPrint('Camera capture error: $e');
      SnackbarHelper.showError('Failed to capture photo: $e');
    }
  }

  Future<void> _pickDocumentFromFiles() async {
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
        documentFiles.addAll(newFiles);
        update();
      }
    } catch (e) {
      debugPrint('File pick error: $e');
      SnackbarHelper.showError('Failed to pick file: $e');
    }
  }

  void removePickedDocumentFile(int index) {
    if (index < 0 || index >= documentFiles.length) return;
    documentFiles.removeAt(index);
    update();
  }

  void addDocument() {
    final docTypeId = selectedTransactionDocumentId.value?.trim() ?? '';
    final docNo = documentNumberController.text.trim();
    if (docTypeId.isEmpty || docNo.isEmpty) {
      SnackbarHelper.showWarning(
        'Please fill all required fields',
        title: 'Error',
      );
      return;
    }

    final editIdx = editingDocumentIndex.value;
    final existingDoc = (editIdx != null && editIdx >= 0 && editIdx < documents.length)
        ? documents[editIdx]
        : null;

    final existingFiles = (existingDoc != null && existingDoc['files'] is List)
        ? List<Map<String, dynamic>>.from(existingDoc['files'] as List)
        : <Map<String, dynamic>>[];

    if (documentFiles.isEmpty && existingFiles.isEmpty) {
      SnackbarHelper.showWarning('Please upload at least one file', title: 'Error');
      return;
    }

    final docTypeName =
        transactionDocumentOptions
            .firstWhereOrNull((e) => e['id'] == docTypeId)?['value']
            ?.toString() ??
            '';

    final localFiles = documentFiles.map((f) {
      final name = f.path.split(Platform.pathSeparator).last;
      final Map<String, dynamic> entry = {'path': f.path, 'name': name};
      try {
        entry['size'] = f.lengthSync();
      } catch (_) {}
      return entry;
    }).toList();

    // Preserve remote files (loaded from the server) during edits
    final remoteFiles = existingFiles.where((f) {
      final path = f['path']?.toString() ?? '';
      return path.startsWith('http') || path.isEmpty;
    }).toList();

    final allFiles = [...remoteFiles, ...localFiles];

    final docData = {
      'id': existingDoc != null
          ? existingDoc['id']
          : DateTime.now().millisecondsSinceEpoch,
      'transactionDocumentId': docTypeId,
      'transactionDocument': docTypeName,
      'documentNumber': docNo,
      'description': documentDescriptionController.text.trim(),
      'files': allFiles,
    };

    if (editIdx != null && editIdx >= 0 && editIdx < documents.length) {
      documents[editIdx] = docData;
      editingDocumentIndex.value = null;
    } else {
      documents.add(docData);
    }
    clearDocumentForm();
    update();
  }

  List<Map<String, dynamic>> buildRetainedFilesList() {
    final retained = <Map<String, dynamic>>[];
    final seenIds = <String>{};

    for (final doc in documents) {
      final docNumber = doc['documentNumber'];
      final docType = doc['transactionDocumentId'] ?? doc['transactionDocument'];
      final description = doc['description'];
      final rawFiles = doc['files'];
      bool addedFromFiles = false;

      if (rawFiles is List) {
        for (final f in rawFiles) {
          if (f is Map) {
            final fid = f['id']?.toString() ?? '';
            if (fid.isNotEmpty &&
                fid.length > 15 &&
                !documentsToDelete.contains(fid) &&
                seenIds.add(fid)) {
              retained.add({
                'id': fid,
                'documentNumber': docNumber,
                'documentType': docType,
                'description': description,
              });
              addedFromFiles = true;
            }
          }
        }
      }

      if (!addedFromFiles) {
        final id = doc['id']?.toString() ?? '';
        if (id.isNotEmpty &&
            id.length > 15 &&
            !documentsToDelete.contains(id) &&
            seenIds.add(id)) {
          retained.add({
            'id': id,
            'documentNumber': docNumber,
            'documentType': docType,
            'description': description,
          });
        }
      }
    }

    return retained;
  }

  void removeDocument(int index) {
    if (index < 0 || index >= documents.length) return;
    final doc = documents[index];
    final id = doc['id']?.toString() ?? '';
    // If it is a persistent database ID (UUID), track it for backend deletion
    if (id.isNotEmpty && id.length > 15) {
      if (!documentsToDelete.contains(id)) {
        documentsToDelete.add(id);
      }
    }
    final rawFiles = doc['files'];
    if (rawFiles is List) {
      for (final f in rawFiles) {
        if (f is Map) {
          final fid = f['id']?.toString() ?? '';
          if (fid.isNotEmpty && fid.length > 15 && !documentsToDelete.contains(fid)) {
            documentsToDelete.add(fid);
          }
        }
      }
    }
    if (editingDocumentIndex.value == index) {
      clearDocumentForm();
    } else if (editingDocumentIndex.value != null && editingDocumentIndex.value! > index) {
      editingDocumentIndex.value = editingDocumentIndex.value! - 1;
    }
    documents.removeAt(index);
    update();
  }

  void editDocument(int index) {
    if (index < 0 || index >= documents.length) return;
    final d = documents[index];
    editingDocumentIndex.value = index;

    selectedTransactionDocumentId.value = d['transactionDocumentId']?.toString();
    documentNumberController.text = d['documentNumber']?.toString() ?? '';
    documentDescriptionController.text = d['description']?.toString() ?? '';

    // Load only local files to form files
    documentFiles.clear();
    final rawFiles = d['files'];
    if (rawFiles is List) {
      for (final f in rawFiles) {
        if (f is Map) {
          final path = f['path']?.toString() ?? '';
          if (path.isNotEmpty && !path.startsWith('http')) {
            final file = File(path);
            if (file.existsSync()) {
              documentFiles.add(file);
            }
          }
        }
      }
    }
    update();
  }

  Future<void> deleteAttachment(String fileId) async {
    if (fileId.length > 15 && !documentsToDelete.contains(fileId)) {
      documentsToDelete.add(fileId);
    }
    try {
      final uri = Uri.parse('${Endpoints.baseUrl}/document/delete/$fileId');
      final body = {'id': fileId};

      final response = await _apiService.putJson(uri, body);

      final status = response is Map ? response['status']?.toString() : null;
      final message = response is Map ? response['message']?.toString() : null;
      if (status?.toLowerCase() == 'success') {
        SnackbarHelper.showSuccess(message ?? 'File deleted successfully');
      } else {
        SnackbarHelper.showError(message ?? 'Failed to delete file');
      }
    } catch (e) {
      SnackbarHelper.showError('Failed to delete file: $e');
    }
  }
}
