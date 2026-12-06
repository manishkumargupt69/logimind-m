import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/utils/url_utils.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/dropdowns/searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/features/operations/execution/tripExecution/views/widgets/trip_deps_history_dialog.dart';

abstract class HubDepsHandler {
  Future<Map<String, dynamic>?> fetchDepsByCn(String cnId, String packageNumber);
  Future<bool> submitDamageIncident({
    required String cnId,
    required String docNumber,
    required String packageNumber,
    required String damageRemark,
    required String damageType,
    required String damageSeverity,
    required DateTime incidentDateTime,
    required String depsType,
    List<File> files = const [],
  });
}

class HubDepsDialog extends StatefulWidget {
  final String cnId;
  final String docNumber;
  final String packageNumber;
  final HubDepsHandler handler;
  final void Function(int incidentCount)? onIncidentsLoaded;

  const HubDepsDialog({
    super.key,
    required this.cnId,
    required this.docNumber,
    required this.packageNumber,
    required this.handler,
    this.onIncidentsLoaded,
  });

  static Future<bool?> show({
    required BuildContext context,
    required String cnId,
    required String docNumber,
    required String packageNumber,
    required HubDepsHandler handler,
    void Function(int incidentCount)? onIncidentsLoaded,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => HubDepsDialog(
        cnId: cnId,
        docNumber: docNumber,
        packageNumber: packageNumber,
        handler: handler,
        onIncidentsLoaded: onIncidentsLoaded,
      ),
    );
  }

  @override
  State<HubDepsDialog> createState() => _HubDepsDialogState();
}

class _HubDepsDialogState extends State<HubDepsDialog> {
  late final TextEditingController _docNumberController;
  late final TextEditingController _ghuNumberController;
  late final TextEditingController _incidentDateController;
  final TextEditingController _remarksController = TextEditingController();

  late DateTime _incidentDateTime;
  String? _resolvedCnId;
  String _depsType = 'Damage';
  String? _damageType;
  String? _damageSeverity;
  final List<File> _selectedFiles = [];

  static const List<String> _depsTypes = ['Damage', 'Pilferage'];

  bool _isLoadingHistory = true;
  bool _isSubmitting = false;
  List<Map<String, dynamic>> _historyIncidents = [];

  @override
  void initState() {
    super.initState();
    _docNumberController = TextEditingController(text: widget.docNumber);
    _ghuNumberController = TextEditingController(text: widget.packageNumber);
    _incidentDateTime = DateTime.now();
    _incidentDateController = TextEditingController(
      text: DateFormat('dd-MMM-yyyy hh:mm a').format(_incidentDateTime),
    );
    _resolvedCnId = widget.cnId.isNotEmpty ? widget.cnId : null;
    _loadDepsHistory();
  }

  @override
  void dispose() {
    _docNumberController.dispose();
    _ghuNumberController.dispose();
    _incidentDateController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _loadDepsHistory() async {
    setState(() => _isLoadingHistory = true);

    final effectiveId = (_resolvedCnId != null && _resolvedCnId!.isNotEmpty)
        ? _resolvedCnId!
        : (widget.cnId.isNotEmpty ? widget.cnId : widget.docNumber);

    final res = await widget.handler.fetchDepsByCn(
      effectiveId,
      widget.packageNumber,
    );

    if (!mounted) return;

    if (res != null && res['status'] == 'success') {
      final List<Map<String, dynamic>> parsed = [];
      final data = res['data'];

      if (data is Map<String, dynamic>) {
        final foundCnId = data['cnId']?.toString();
        if (foundCnId != null && foundCnId.isNotEmpty) {
          _resolvedCnId = foundCnId;
        }

        final rawIncidents = data['incidents'];
        if (rawIncidents is List) {
          for (final inc in rawIncidents) {
            if (inc is Map<String, dynamic>) {
              parsed.add(inc);
            }
          }
        }
      }

      setState(() {
        _historyIncidents = parsed;
        _isLoadingHistory = false;
      });

      if (parsed.isNotEmpty) {
        widget.onIncidentsLoaded?.call(parsed.length);
      }
    } else {
      setState(() {
        _historyIncidents = [];
        _isLoadingHistory = false;
      });
    }
  }

  Future<void> _pickIncidentDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _incidentDateTime.isAfter(now) ? now : _incidentDateTime,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 1)),
    );
    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_incidentDateTime),
      );
      if (pickedTime != null && mounted) {
        setState(() {
          _incidentDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
          _incidentDateController.text =
              DateFormat('dd-MMM-yyyy hh:mm a').format(_incidentDateTime);
        });
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (picked != null) {
        setState(() {
          _selectedFiles.add(File(picked.path));
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      SnackbarHelper.showError('Could not pick image: $e', title: 'Error');
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: Color(0xFF385386)),
                title: const Text('Take Photo (Camera)', style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: Color(0xFF385386)),
                title: const Text('Choose from Gallery', style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_damageType == null || _damageType!.isEmpty) {
      SnackbarHelper.showWarning('Please select an incident type.', title: 'Warning');
      return;
    }
    if (_damageSeverity == null || _damageSeverity!.isEmpty) {
      SnackbarHelper.showWarning('Please select severity.', title: 'Warning');
      return;
    }
    final remark = _remarksController.text.trim();
    if (remark.isEmpty) {
      SnackbarHelper.showWarning('Please enter remarks.', title: 'Warning');
      return;
    }

    setState(() => _isSubmitting = true);

    final effectiveCnId = (_resolvedCnId != null && _resolvedCnId!.isNotEmpty)
        ? _resolvedCnId!
        : (widget.cnId.isNotEmpty ? widget.cnId : widget.docNumber);

    final success = await widget.handler.submitDamageIncident(
      cnId: effectiveCnId,
      docNumber: widget.docNumber,
      packageNumber: widget.packageNumber,
      damageRemark: remark,
      damageType: _damageType!,
      damageSeverity: _damageSeverity!,
      incidentDateTime: _incidentDateTime,
      depsType: _depsType,
      files: _selectedFiles,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;

    return CommonFormDialog(
      title: 'DEPS - Incident ${widget.packageNumber.isNotEmpty ? widget.packageNumber : widget.docNumber}',
      maxHeight: screenH * 0.94,
      maxWidth: screenW.clamp(320.0, 720.0),
      headerColor: const Color(0xFF385386),
      showCloseIcon: true,
      onClose: () => Navigator.of(context).pop(),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      showFooter: true,
      customFooter: _buildFooter(),
      children: [
        // ── Row 1: Document No. & GHU Number (Read-only) ────
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 420;
            if (isNarrow) {
              return Column(
                children: [
                  CustomTextField(
                    label: 'Document No.',
                    hintText: '',
                    controller: _docNumberController,
                    readOnly: true,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'GHU Number',
                    hintText: '',
                    controller: _ghuNumberController,
                    readOnly: true,
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Document No.',
                    hintText: '',
                    controller: _docNumberController,
                    readOnly: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    label: 'GHU Number',
                    hintText: '',
                    controller: _ghuNumberController,
                    readOnly: true,
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 12),

        // ── Row 2: DEPS Type * & Incident Date * ─────────────
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 420;
            if (isNarrow) {
              return Column(
                children: [
                  _buildTypeDropdown(),
                  const SizedBox(height: 12),
                  _buildIncidentDateField(),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: _buildTypeDropdown()),
                const SizedBox(width: 12),
                Expanded(child: _buildIncidentDateField()),
              ],
            );
          },
        ),

        const SizedBox(height: 12),

        // ── Row 3: Incident Type * & Severity * ──────────────
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 420;
            if (isNarrow) {
              return Column(
                children: [
                  _buildIncidentTypeDropdown(),
                  const SizedBox(height: 12),
                  _buildSeverityDropdown(),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: _buildIncidentTypeDropdown()),
                const SizedBox(width: 12),
                Expanded(child: _buildSeverityDropdown()),
              ],
            );
          },
        ),

        const SizedBox(height: 12),

        // ── Row 4: Remarks * ─────────────────────────────────
        CustomTextField(
          controller: _remarksController,
          label: 'Remarks',
          hintText: 'Enter Remarks',
          maxLines: 3,
          isRequired: true,
        ),

        const SizedBox(height: 14),

        // ── Row 5: Upload Images * ────────────────────────────
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Upload Images *',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // Upload Action Box
                  InkWell(
                    onTap: _showImagePickerOptions,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF93C5FD),
                          style: BorderStyle.solid,
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.cloud_upload_rounded,
                            color: Color(0xFF2563EB),
                            size: 26,
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Upload',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Image Previews with Delete Badge
                  ..._selectedFiles.asMap().entries.map((entry) {
                    final index = entry.key;
                    final file = entry.value;

                    return Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(7),
                              child: Image.file(
                                file,
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, error, stackTrace) => const Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 28,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: -6,
                            right: -6,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _selectedFiles.removeAt(index);
                                });
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFDC2626),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
        const SizedBox(height: 14),

        // ── History Section ──────────────────────────────────
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'History',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),

            if (_isLoadingHistory)
              const SizedBox(
                height: 100,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF385386)),
                  ),
                ),
              )
            else if (_historyIncidents.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Text(
                  'No history records found.',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFF64748B),
                  ),
                ),
              )
            else
              _buildHistoryCards(),
          ],
        ),
      ],
    );
  }

  Widget _buildTypeDropdown() {
    return SearchableDropdown<String>(
      label: 'DEPS Type',
      hint: 'Select DEPS Type',
      isRequired: true,
      value: _depsType,
      items: _depsTypes
          .map((t) => SearchableDropdownItem<String>(
                value: t,
                label: t,
              ))
          .toList(),
      onChanged: (val) {
        if (val != null) setState(() => _depsType = val);
      },
    );
  }

  Widget _buildIncidentDateField() {
    return CustomTextField(
      controller: _incidentDateController,
      label: 'Incident Date',
      isRequired: true,
      readOnly: true,
      hintText: 'Select incident date',
      suffixIcon: const Icon(
        Icons.calendar_month_outlined,
        size: 18,
        color: Color(0xFF64748B),
      ),
      onTap: _pickIncidentDateTime,
    );
  }

  Widget _buildIncidentTypeDropdown() {
    return LazyMockupSearchableDropdown<String>(
      label: 'Incident Type',
      hint: 'Select type',
      isRequired: true,
      value: _damageType,
      endpoint: Endpoints.searchGeneralCode(),
      optionLabel: 'codeValue',
      optionValue: 'codeValue',
      labelField: 'codeValue',
      payload: const {
        "sortOrder": "asc",
        "sortBy": "",
        "filters": {
          "codeType": "DEPSDamageType",
        },
        "select": {
          "codeValue": true,
        },
        "page": 1,
        "limit": 10,
      },
      onChanged: (val) {
        setState(() => _damageType = val);
      },
    );
  }

  Widget _buildSeverityDropdown() {
    return LazyMockupSearchableDropdown<String>(
      label: 'Severity',
      hint: 'Select Severity',
      isRequired: true,
      value: _damageSeverity,
      endpoint: Endpoints.searchGeneralCode(),
      optionLabel: 'codeValue',
      optionValue: 'codeValue',
      labelField: 'codeValue',
      payload: const {
        "sortOrder": "asc",
        "sortBy": "",
        "filters": {
          "codeType": "DEPSDamageSeverity",
        },
        "select": {
          "codeValue": true,
        },
        "page": 1,
        "limit": 10,
      },
      onChanged: (val) {
        setState(() => _damageSeverity = val);
      },
    );
  }

  Widget _buildHistoryCards() {
    return Column(
      children: _historyIncidents.asMap().entries.map((entry) {
        final index = entry.key;
        final inc = entry.value;
        return _buildIncidentCard(inc, index + 1);
      }).toList(),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase().trim()) {
      case 'critical':
        return const Color(0xFFDC2626);
      case 'severe':
        return const Color(0xFFEA580C);
      case 'moderate':
        return const Color(0xFFD97706);
      case 'minor':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF64748B);
    }
  }

  Widget _buildIncidentCard(Map<String, dynamic> inc, int seq) {
    final incidentNumber = inc['depsIncidentNumber']?.toString() ?? '—';
    final caseNumber = inc['depsCaseNumber']?.toString() ?? '—';
    final severity = inc['damageSeverity']?.toString() ?? '—';
    final damageType = inc['damageType']?.toString() ?? '—';
    final remarks = inc['damageRemark']?.toString() ?? inc['incidentDescription']?.toString() ?? '—';
    final event = inc['incidentEvent']?.toString() ?? inc['incidentLocation']?.toString() ?? '—';
    final dateTime = inc['incidentDateTime']?.toString() ?? inc['reportDate']?.toString() ?? '—';

    final titleText = incidentNumber != '—' && incidentNumber.isNotEmpty
        ? (caseNumber != '—' && caseNumber.isNotEmpty ? '$caseNumber • $incidentNumber' : incidentNumber)
        : (caseNumber != '—' ? caseNumber : 'Incident #$seq');

    final severityColor = _getSeverityColor(severity);

    final rawPhotos = inc['photosVideos'] ?? inc['images'] ?? inc['photos'];
    final List<String> photos = [];
    if (rawPhotos is List) {
      for (final p in rawPhotos) {
        if (p is Map) {
          final sUrl = p['signedUrl'] ??
              p['signed_url'] ??
              p['signedURL'] ??
              p['url'] ??
              p['path'] ??
              p['fileUrl'] ??
              p['file_url'];
          if (sUrl != null && sUrl.toString().trim().isNotEmpty) {
            photos.add(sUrl.toString().trim());
          }
        } else if (p != null) {
          final s = p.toString().trim();
          if (s.isNotEmpty) {
            if (s.startsWith('{') && (s.contains('signedUrl') || s.contains('url'))) {
              try {
                final decoded = jsonDecode(s);
                if (decoded is Map) {
                  final sUrl = decoded['signedUrl'] ?? decoded['signed_url'] ?? decoded['url'];
                  if (sUrl != null && sUrl.toString().trim().isNotEmpty) {
                    photos.add(sUrl.toString().trim());
                    continue;
                  }
                }
              } catch (_) {}
            }
            photos.add(s);
          }
        }
      }
    } else if (rawPhotos is Map) {
      final sUrl = rawPhotos['signedUrl'] ??
          rawPhotos['signed_url'] ??
          rawPhotos['signedURL'] ??
          rawPhotos['url'] ??
          rawPhotos['path'] ??
          rawPhotos['fileUrl'] ??
          rawPhotos['file_url'];
      if (sUrl != null && sUrl.toString().trim().isNotEmpty) {
        photos.add(sUrl.toString().trim());
      }
    } else if (rawPhotos is String && rawPhotos.isNotEmpty) {
      final trimmed = rawPhotos.trim();
      if (trimmed.startsWith('[') || trimmed.startsWith('{')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is List) {
            for (final e in decoded) {
              if (e is Map) {
                final sUrl = e['signedUrl'] ?? e['signed_url'] ?? e['url'];
                if (sUrl != null && sUrl.toString().trim().isNotEmpty) {
                  photos.add(sUrl.toString().trim());
                }
              } else if (e != null) {
                final s = e.toString().trim();
                if (s.isNotEmpty) photos.add(s);
              }
            }
          } else if (decoded is Map) {
            final sUrl = decoded['signedUrl'] ?? decoded['signed_url'] ?? decoded['url'];
            if (sUrl != null && sUrl.toString().trim().isNotEmpty) {
              photos.add(sUrl.toString().trim());
            }
          }
        } catch (_) {
          photos.add(trimmed);
        }
      } else {
        photos.add(trimmed);
      }
    }

    return CommonItemCard(
      index: seq,
      margin: const EdgeInsets.only(bottom: 10),
      title: titleText,
      subtitle: event != '—' ? event : null,
      tag: severity != '—'
          ? CommonCardBadge(
              label: severity,
              backgroundColor: severityColor.withValues(alpha: 0.12),
              textColor: severityColor,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildCardStatTile(
                  icon: Icons.report_problem_outlined,
                  label: 'TYPE',
                  value: damageType,
                  color: const Color(0xFFDC2626),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCardStatTile(
                  icon: Icons.access_time_rounded,
                  label: 'DATE',
                  value: dateTime,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),

          if (remarks.isNotEmpty && remarks != '—') ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.notes_rounded, size: 12, color: Color(0xFF64748B)),
                      SizedBox(width: 4),
                      Text(
                        'REMARKS',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    remarks,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (photos.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.photo_library_outlined, size: 12, color: Color(0xFF64748B)),
                const SizedBox(width: 4),
                Text(
                  'PHOTOS (${photos.length})',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.3,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => showDepsImagePreviewDialog(
                    context,
                    photos.first,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.visibility_outlined, size: 12, color: Color(0xFF2563EB)),
                        SizedBox(width: 3),
                        Text(
                          'View Image',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: photos.map((img) {
                  final fullUrl = UrlUtils.resolveUrl(img);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => showDepsImagePreviewDialog(context, fullUrl),
                      borderRadius: BorderRadius.circular(8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Image.network(
                            fullUrl,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                width: 56,
                                height: 56,
                                color: const Color(0xFFF1F5F9),
                                child: const Center(
                                  child: SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (ctx, error, stackTrace) => Container(
                              width: 56,
                              height: 56,
                              color: const Color(0xFFE2E8F0),
                              child: const Icon(
                                Icons.broken_image_outlined,
                                size: 22,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCardStatTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value.isNotEmpty ? value : '—',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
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
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
            label: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: _isSubmitting ? null : _submit,
            icon: _isSubmitting
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.check_rounded, size: 14, color: Colors.white),
            label: Text(
              _isSubmitting ? 'Confirming...' : 'Confirm',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
          ),
        ],
      ),
    );
  }
}
