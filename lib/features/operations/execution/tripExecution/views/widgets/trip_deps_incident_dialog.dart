import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/searchable_dropdown.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import '../../controllers/trip_execution_detail_controller.dart';
import 'trip_deps_history_dialog.dart';

class TripDepsIncidentDialog extends StatefulWidget {
  final String cnId;
  final String docNumber;
  final String packageNumber;
  final String damagePurpose; // 'loading' or 'unloading'
  final TripExecutionDetailController controller;

  const TripDepsIncidentDialog({
    super.key,
    required this.cnId,
    required this.docNumber,
    required this.packageNumber,
    required this.damagePurpose,
    required this.controller,
  });

  @override
  State<TripDepsIncidentDialog> createState() => _TripDepsIncidentDialogState();
}

class _TripDepsIncidentDialogState extends State<TripDepsIncidentDialog> {
  // Form controllers & values
  late final TextEditingController _docNumberController;
  late final TextEditingController _ghuNumberController;
  late final TextEditingController _incidentDateController;
  final _remarksController = TextEditingController();
  late DateTime _incidentDateTime;
  String? _resolvedCnId;
  String _depsType = 'Damage';
  String? _damageType;
  String? _damageSeverity;
  final List<File> _selectedFiles = [];

  // Dropdown options
  static const List<String> _depsTypes = ['Damage', 'Pilferage'];

  // State
  bool _isLoadingHistory = true;
  bool _isSubmitting = false;
  List<TripDepsIncidentItem> _historyIncidents = [];

  @override
  void initState() {
    super.initState();
    final cleanPkg = (widget.packageNumber != '-' && widget.packageNumber != '—')
        ? widget.packageNumber.trim()
        : '';
    _docNumberController = TextEditingController(text: widget.docNumber);
    _ghuNumberController = TextEditingController(text: cleanPkg);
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

    final effectivePkg = (widget.packageNumber != '-' && widget.packageNumber != '—')
        ? widget.packageNumber.trim()
        : '';

    final res = await widget.controller.fetchDepsHistory(
      effectiveId,
      ghuSerialNo: effectivePkg.isNotEmpty ? effectivePkg : null,
    );

    if (!mounted) return;

    if (res != null) {
      final List<TripDepsIncidentItem> parsed = [];
      final data = res['data'];

      if (data is List) {
        for (int i = 0; i < data.length; i++) {
          final item = data[i];
          if (item is Map<String, dynamic>) {
            parsed.add(TripDepsIncidentItem.fromMap(item, i + 1));
          }
        }
      } else if (data is Map<String, dynamic>) {
        final foundCnId = data['cnId']?.toString();
        if (foundCnId != null && foundCnId.isNotEmpty) {
          _resolvedCnId = foundCnId;
          debugPrint('[TripDepsIncidentDialog] Captured cnId from history: $_resolvedCnId');
        }

        // May contain depsCase -> depsIncidents
        dynamic rawIncidents;
        String? defaultCaseNum;

        if (data['depsCase'] is Map<String, dynamic>) {
          final depsCase = data['depsCase'] as Map<String, dynamic>;
          defaultCaseNum = depsCase['depsCaseNumber']?.toString() ?? depsCase['caseNumber']?.toString();
          rawIncidents = depsCase['depsIncidents'] ?? depsCase['incidents'];
        } else {
          defaultCaseNum = data['depsCaseNumber']?.toString() ?? data['caseNumber']?.toString();
          rawIncidents = data['depsIncidents'] ?? data['incidents'] ?? data['items'] ?? data['history'];
        }

        if (rawIncidents is List) {
          for (int i = 0; i < rawIncidents.length; i++) {
            final inc = rawIncidents[i];
            if (inc is Map<String, dynamic>) {
              parsed.add(
                TripDepsIncidentItem.fromMap(
                  inc,
                  i + 1,
                  defaultCaseNumber: defaultCaseNum,
                ),
              );
            }
          }
        } else if (data.containsKey('depsIncident') && data['depsIncident'] is Map<String, dynamic>) {
          parsed.add(
            TripDepsIncidentItem.fromMap(
              data['depsIncident'] as Map<String, dynamic>,
              1,
              defaultCaseNumber: defaultCaseNum,
            ),
          );
        } else if (data.containsKey('id') || data.containsKey('depsIncidentNumber')) {
          parsed.add(TripDepsIncidentItem.fromMap(data, 1));
        }
      }

      setState(() {
        _historyIncidents = parsed;
        _isLoadingHistory = false;
      });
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
      SnackbarHelper.showError('Could not pick image: $e', title: 'Upload Error');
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
      SnackbarHelper.showWarning('Please select an incident type.', title: 'Incident Type Required');
      return;
    }
    if (_damageSeverity == null || _damageSeverity!.isEmpty) {
      SnackbarHelper.showWarning('Please select severity.', title: 'Severity Required');
      return;
    }
    final remark = _remarksController.text.trim();
    if (remark.isEmpty) {
      SnackbarHelper.showWarning('Please enter remarks.', title: 'Remarks Required');
      return;
    }

    setState(() => _isSubmitting = true);

    final effectiveCnId = (_resolvedCnId != null && _resolvedCnId!.isNotEmpty)
        ? _resolvedCnId!
        : (widget.cnId.isNotEmpty ? widget.cnId : widget.docNumber);

    debugPrint('[TripDepsIncidentDialog._submit] Submitting with cnId: $effectiveCnId (resolved: $_resolvedCnId, widget.cnId: ${widget.cnId})');

    final effectivePkg = _ghuNumberController.text.trim();
    final submitPkg = (effectivePkg != '-' && effectivePkg != '—') ? effectivePkg : '';

    final success = await widget.controller.submitDamageIncident(
      cnId: effectiveCnId,
      docNumber: widget.docNumber,
      packageNumber: submitPkg,
      damagePurpose: widget.damagePurpose.toLowerCase() == 'unloading' ? 'receipt' : widget.damagePurpose,
      depsType: _depsType,
      damageType: _damageType!,
      damageSeverity: _damageSeverity!,
      damageRemark: remark,
      incidentDateTime: _incidentDateTime,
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

    final effectivePkg = _ghuNumberController.text.trim();
    final titleSuffix = (effectivePkg.isNotEmpty && effectivePkg != '-' && effectivePkg != '—')
        ? effectivePkg
        : widget.docNumber;

    return CommonFormDialog(
      title: 'DEPS - Incident $titleSuffix',
      maxHeight: screenH * 0.94,
      maxWidth: screenW.clamp(320.0, 720.0),
      headerColor: const Color(0xFF385386),
      showCloseIcon: true,
      onClose: () => Navigator.of(context).pop(),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      showFooter: true,
      customFooter: _buildFooter(),
      children: [
        // ── Row 1: Document No. & GHU Number (Autofilled Read-only) ────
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

        // ── Row 2: Type * & Incident Date * ───────────────────────────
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

        // ── Row 3: Incident Type * & Severity * ───────────────────────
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

        // ── Row 4: Remarks * ──────────────────────────────────────────
        CustomTextField(
          controller: _remarksController,
          label: 'Remarks',
          hintText: 'Enter Remarks',
          maxLines: 3,
          isRequired: true,
        ),

        const SizedBox(height: 14),

        // ── Row 5: Upload Images * ─────────────────────────────────────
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

        // ── History Section ───────────────────────────────────────────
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
      hint: 'Select Incident Type',
      isRequired: true,
      value: _damageType,
      endpoint: Endpoints.searchGeneralCode(),
      optionLabel: 'codeValue',
      optionValue: 'codeValue',
      labelField: 'codeValue',
      payload: const {
        "sortBy": "",
        "sortOrder": "asc",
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
        "sortBy": "",
        "sortOrder": "asc",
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
      children: _historyIncidents.map((inc) => _buildIncidentCard(inc)).toList(),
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

  Widget _buildIncidentCard(TripDepsIncidentItem inc) {
    final titleText = inc.incidentNumber != '—' && inc.incidentNumber.isNotEmpty
        ? (inc.caseNumber != '—' && inc.caseNumber.isNotEmpty
            ? '${inc.caseNumber} • ${inc.incidentNumber}'
            : inc.incidentNumber)
        : (inc.caseNumber != '—' ? inc.caseNumber : 'Incident #${inc.seq}');

    final subtitleText = inc.locationEvent != '—' ? inc.locationEvent : null;
    final severityColor = _getSeverityColor(inc.severity);

    return CommonItemCard(
      index: inc.seq,
      margin: const EdgeInsets.only(bottom: 10),
      title: titleText,
      subtitle: subtitleText,
      tag: inc.severity != '—'
          ? CommonCardBadge(
              label: inc.severity,
              backgroundColor: severityColor.withValues(alpha: 0.12),
              textColor: severityColor,
            )
          : null,
      actions: [
        if (inc.damageType != '—' || inc.type != '—')
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Text(
              inc.damageType != '—' ? inc.damageType : inc.type,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1D4ED8),
              ),
            ),
          ),
      ],
      bodyPadding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 2x2 Grid: Incident Date, Reported Date, Type, Damage Type
          Row(
            children: [
              Expanded(
                child: _buildCardStatTile(
                  icon: Icons.calendar_month_outlined,
                  label: 'Incident Date',
                  value: inc.incidentDate,
                  color: const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCardStatTile(
                  icon: Icons.schedule_rounded,
                  label: 'Reported Date',
                  value: inc.reportedDate,
                  color: const Color(0xFF6366F1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildCardStatTile(
                  icon: Icons.report_problem_outlined,
                  label: 'Type',
                  value: inc.type,
                  color: const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCardStatTile(
                  icon: Icons.broken_image_outlined,
                  label: 'Damage Type',
                  value: inc.damageType,
                  color: const Color(0xFFDC2626),
                ),
              ),
            ],
          ),

          // Remarks Tile (if present)
          if (inc.remarks.isNotEmpty && inc.remarks != '—') ...[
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
                    inc.remarks,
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

          // Images Thumbnails (if present)
          if (inc.images.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.photo_library_outlined, size: 12, color: Color(0xFF64748B)),
                const SizedBox(width: 4),
                Text(
                  'PHOTOS (${inc.images.length})',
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
                    inc.images.first,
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
                children: inc.images.map((img) {
                  final fullUrl = resolveDepsImageUrl(img);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => showDepsImagePreviewDialog(context, fullUrl),
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        children: [
                          ClipRRect(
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
                                errorBuilder: (context, error, stackTrace) => Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE2E8F0),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.broken_image_outlined,
                                    size: 22,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 3,
                            bottom: 3,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.zoom_in,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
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
