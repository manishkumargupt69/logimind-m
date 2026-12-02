import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/dropdowns/searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import '../controllers/cn_form_controller.dart';

class BookingExecutionPlanStep extends StatefulWidget {
  final CnFormController controller;

  const BookingExecutionPlanStep({super.key, required this.controller});

  @override
  State<BookingExecutionPlanStep> createState() =>
      _BookingExecutionPlanStepState();
}

class _BookingExecutionPlanStepState extends State<BookingExecutionPlanStep> {
  bool _isTableView = false; // Default to card view for better mobile UX

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final controller = widget.controller;

    return Obx(() {
      if (!controller.hasBasicInfoForExecutionPlan) {
        return _EmptyState(onGoToBasicInfo: () => controller.goToStep(0));
      }

      final rows = controller.executionPlanRows;
      if (rows.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 64,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  'No jobs available',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Select Sub Service in Basic Info to see the execution plan.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => controller.goToStep(0),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Go to Basic Info'),
                ),
              ],
            ),
          ),
        );
      }

      final services = controller.totalExecutionServices;
      final jobs = controller.totalExecutionJobs;
      final tasks = controller.totalExecutionTasks;

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Column(
              children: [
                // Compact 1-line metrics bar
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _MiniMetric(
                        icon: Icons.workspaces_outlined,
                        label: 'Total Services',
                        value: '$services',
                        color: const Color(0xFF0284C7),
                      ),
                      Container(
                        height: 18,
                        width: 1,
                        color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                      ),
                      _MiniMetric(
                        icon: Icons.list_alt_outlined,
                        label: 'Total Jobs',
                        value: '$jobs',
                        color: const Color(0xFF6366F1),
                      ),
                      Container(
                        height: 18,
                        width: 1,
                        color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                      ),
                      _MiniMetric(
                        icon: Icons.checklist_outlined,
                        label: 'Total Tasks',
                        value: '$tasks',
                        color: const Color(0xFF10B981),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            'Jobs List',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.swap_vert_rounded, size: 12, color: theme.colorScheme.primary),
                                const SizedBox(width: 2),
                                Text(
                                  'Drag to reorder',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: _isTableView ? 'Switch to Cards' : 'Switch to Table',
                      onPressed: () {
                        setState(() => _isTableView = !_isTableView);
                      },
                      icon: Icon(
                        _isTableView
                            ? Icons.view_agenda_outlined
                            : Icons.table_rows_outlined,
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: () => _openAddJobDialog(context),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Job'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF22C55E),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _isTableView
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Card(
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: _ExecutionPlanTable(
                          controller: controller,
                          onShowTasks: (jobName, tasks) =>
                              _showTasksSheet(context, jobName, tasks),
                          onAddJobAfterLine: (idx) =>
                              _openAddJobDialog(context, initialLineIndex: idx),
                        ),
                      ),
                    ),
                  )
                : _ExecutionPlanCards(
                    controller: controller,
                    onShowTasks: (jobName, tasks) =>
                        _showTasksSheet(context, jobName, tasks),
                    onAddJobAfterLine: (idx) =>
                        _openAddJobDialog(context, initialLineIndex: idx),
                  ),
          ),
        ],
      );
    });
  }

  void _showTasksSheet(BuildContext context, String jobName, List tasks) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tasks',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            jobName,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Divider(height: 24),
                if (tasks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('No tasks configured for this job.')),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: tasks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final t = tasks[idx] as Map;
                        final seq = t['sequence'] ?? idx + 1;
                        final name = (t['name'] ?? '-').toString();
                        final mandatory = t['mandatory'] == true;
                        final multiUser = t['multiUser'] == true;
                        final repeat = t['repeat'] == true;

                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: theme.colorScheme.outlineVariant),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: theme.colorScheme.primary,
                                    child: Text(
                                      '$seq',
                                      style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      name,
                                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  CommonCardBadge.dot(
                                    label: 'MANDATORY: ${mandatory ? "YES" : "NO"}',
                                    color: mandatory ? const Color(0xFFDC2626) : const Color(0xFF64748B),
                                  ),
                                  CommonCardBadge.dot(
                                    label: 'MULTI USER: ${multiUser ? "YES" : "NO"}',
                                    color: multiUser ? const Color(0xFF1D4ED8) : const Color(0xFF64748B),
                                  ),
                                  CommonCardBadge.dot(
                                    label: 'REPEAT: ${repeat ? "YES" : "NO"}',
                                    color: repeat ? const Color(0xFF7C3AED) : const Color(0xFF64748B),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openAddJobDialog(BuildContext context, {int? initialLineIndex}) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _AddJobDialog(
        controller: widget.controller,
        initialLineIndex: initialLineIndex,
      ),
    );
  }

  void _openAddJobSheet(BuildContext context) {
    widget.controller.prepareAddJobFormFromSelection();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return Obx(() {
          final controller = widget.controller;
          final idx = controller.selectedExecutionRowIndex.value;
          final row =
              (idx == null ||
                  idx < 0 ||
                  idx >= controller.executionPlanRows.length)
              ? null
              : controller.executionPlanRows[idx];

          final serviceName = (row?['serviceName'] ?? '').toString();
          final subServiceName = (row?['subServiceName'] ?? '').toString();
          final jobType = (row?['jobType'] ?? '').toString();
          final jobLocation = (row?['jobLocation'] ?? '').toString();

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 12,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final twoCols = constraints.maxWidth > 700;
                  final fieldW = twoCols
                      ? (constraints.maxWidth - 12) / 2
                      : constraints.maxWidth;
                  return SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Add Job',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            SizedBox(
                              width: fieldW,
                              child: _ReadOnlyField(
                                label: 'Service',
                                value: serviceName,
                              ),
                            ),
                            SizedBox(
                              width: fieldW,
                              child: _ReadOnlyField(
                                label: 'Sub Service',
                                value: subServiceName,
                              ),
                            ),
                            SizedBox(
                              width: fieldW,
                              child: _ReadOnlyField(
                                label: 'Job Type',
                                value: jobType,
                              ),
                            ),
                            SizedBox(
                              width: fieldW,
                              child: _ReadOnlyField(
                                label: 'Job Location',
                                value: jobLocation,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            SizedBox(
                              width: fieldW,
                              child: TextFormField(
                                controller: controller.jobNameController,
                                decoration: InputDecoration(
                                  labelText: 'Job Name *',
                                  hintText: 'Enter Job Name',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                                textInputAction: TextInputAction.next,
                              ),
                            ),
                            SizedBox(
                              width: fieldW,
                              child: TextFormField(
                                controller: controller.jobInstructionController,
                                decoration: InputDecoration(
                                  labelText: 'Instruction',
                                  hintText: 'Enter Instruction',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                                textInputAction: TextInputAction.next,
                              ),
                            ),
                            SizedBox(
                              width: constraints.maxWidth,
                              child: TextFormField(
                                controller: controller.jobDescriptionController,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  labelText: 'Description',
                                  hintText: 'Enter Description',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: fieldW,
                              child: TextFormField(
                                controller: controller.jobSequenceController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: InputDecoration(
                                  labelText: 'Sequence',
                                  hintText: 'Enter Sequence',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ValueListenableBuilder<TextEditingValue>(
                                valueListenable: controller.jobNameController,
                                builder: (_, v, _) {
                                  final canSubmit = v.text.trim().isNotEmpty;
                                  return ElevatedButton(
                                    onPressed: canSubmit
                                        ? () {
                                            controller.addExecutionJobFromForm();
                                            Navigator.of(ctx).pop();
                                          }
                                        : null,
                                    child: const Text('Add'),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        });
      },
    );
  }
}

class _AddJobDialog extends StatefulWidget {
  final CnFormController controller;
  final int? initialLineIndex;

  const _AddJobDialog({
    required this.controller,
    this.initialLineIndex,
  });

  @override
  State<_AddJobDialog> createState() => _AddJobDialogState();
}

class _AddJobDialogState extends State<_AddJobDialog> {
  bool _isLinehaul = false;
  bool _isMandatory = false;
  int? _selectedLineIndex;
  String? _selectedJobId;
  Map<String, dynamic>? _selectedJob;
  List<Map<String, dynamic>> _allJobs = [];
  bool _isLoadingJobs = true;
  // Linehaul specific fields
  String? _selectedGeoType = 'City';
  String? _selectedLocationId;
  Map<String, dynamic>? _selectedLocation;

  final TextEditingController _kmController = TextEditingController();
  final TextEditingController _transitTimeController = TextEditingController();
  final TextEditingController _nextLegKmController = TextEditingController();
  final TextEditingController _nextLegTransitTimeController = TextEditingController();

  static const List<String> _geoTypes = ['City', 'State', 'Country', 'ShipPoint'];

  Uri _getLocationEndpoint() {
    switch (_selectedGeoType) {
      case 'State':
        return Endpoints.searchState();
      case 'Country':
        return Endpoints.searchCountry();
      case 'ShipPoint':
        return Endpoints.searchShipPoint();
      case 'City':
      default:
        return Endpoints.searchCity();
    }
  }

  String _getLocationLabelField() {
    switch (_selectedGeoType) {
      case 'State':
      case 'Country':
      case 'ShipPoint':
        return 'nameCode';
      case 'City':
      default:
        return 'name';
    }
  }

  String _getLocationOptionLabel() {
    switch (_selectedGeoType) {
      case 'State':
      case 'Country':
      case 'ShipPoint':
        return 'nameCode';
      case 'City':
      default:
        return 'name';
    }
  }

  List<int> _getMatchingLineIndices([bool? isLinehaul]) {
    final linehaul = isLinehaul ?? _isLinehaul;
    final rows = widget.controller.executionPlanRows;
    final indices = <int>[];
    for (int i = 0; i < rows.length; i++) {
      final r = rows[i];
      final type = (r['jobType'] ?? '').toString().toUpperCase();
      final isTransport = type.contains('TRANSPORT') && !type.contains('NON');
      if (linehaul ? isTransport : !isTransport) {
        indices.add(i);
      }
    }
    return indices;
  }

  void _onLinehaulToggled(bool val) {
    setState(() {
      _isLinehaul = val;
      _selectedJobId = null;
      _selectedJob = null;
      final matching = _getMatchingLineIndices(val);
      if (_selectedLineIndex == null || !matching.contains(_selectedLineIndex)) {
        _selectedLineIndex = matching.isNotEmpty ? matching.last : null;
      }
      if (!_isLinehaul) {
        _selectedGeoType = 'City';
        _selectedLocationId = null;
        _selectedLocation = null;
        _kmController.clear();
        _transitTimeController.clear();
        _nextLegKmController.clear();
        _nextLegTransitTimeController.clear();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    final matching = _getMatchingLineIndices(false);
    if (widget.initialLineIndex != null && matching.contains(widget.initialLineIndex)) {
      _selectedLineIndex = widget.initialLineIndex;
    } else if (widget.controller.selectedExecutionRowIndex.value != null &&
        matching.contains(widget.controller.selectedExecutionRowIndex.value)) {
      _selectedLineIndex = widget.controller.selectedExecutionRowIndex.value;
    } else if (matching.isNotEmpty) {
      _selectedLineIndex = matching.last;
    }
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    final jobs = await widget.controller.fetchAvailableJobsForAdd();
    if (mounted) {
      setState(() {
        _allJobs = jobs;
        _isLoadingJobs = false;
      });
    }
  }

  List<SearchableDropdownItem<String>> get _jobDropdownItems {
    return _allJobs.map((j) {
      final jobNameObj = j['jobName'] as Map?;
      final name = (jobNameObj?['nameCode'] ??
              jobNameObj?['jobCode'] ??
              j['descriptions'] ??
              'Job')
          .toString()
          .trim();
      return SearchableDropdownItem<String>(
        value: j['id']?.toString() ?? '',
        label: name,
      );
    }).where((item) => item.value.isNotEmpty).toList();
  }

  @override
  void dispose() {
    _kmController.dispose();
    _transitTimeController.dispose();
    _nextLegKmController.dispose();
    _nextLegTransitTimeController.dispose();
    super.dispose();
  }

  void _onAdd() {
    if (_selectedJob == null) {
      SnackbarHelper.showError('Please select a Job');
      return;
    }

    final rows = widget.controller.executionPlanRows;
    final matching = _getMatchingLineIndices();
    final afterIdx = (_selectedLineIndex != null && matching.contains(_selectedLineIndex))
        ? _selectedLineIndex!
        : (matching.isNotEmpty ? matching.last : (rows.isNotEmpty ? rows.length - 1 : -1));

    if (_isLinehaul) {
      if (_selectedGeoType == null || _selectedGeoType!.trim().isEmpty) {
        SnackbarHelper.showError('Please select Geo Type');
        return;
      }
      if (_selectedLocation == null && (_selectedLocationId == null || _selectedLocationId!.isEmpty)) {
        SnackbarHelper.showError('Please select Location');
        return;
      }
      if (_kmController.text.trim().isEmpty) {
        SnackbarHelper.showError('Please enter KM');
        return;
      }
      if (_transitTimeController.text.trim().isEmpty) {
        SnackbarHelper.showError('Please enter Transit Time');
        return;
      }
      if (_nextLegKmController.text.trim().isEmpty) {
        SnackbarHelper.showError('Please enter Next Leg KM');
        return;
      }
      if (_nextLegTransitTimeController.text.trim().isEmpty) {
        SnackbarHelper.showError('Please enter Next Leg Transit Time');
        return;
      }
    }

    final locationName = _selectedLocation?['name'] ??
        _selectedLocation?['nameCode'] ??
        _selectedLocation?['cleanName'] ??
        _selectedLocation?['locationName'];

    widget.controller.insertExecutionJobAfter(
      afterLineIndex: afterIdx,
      selectedJob: _selectedJob!,
      isLinehaul: _isLinehaul,
      mandatory: _isMandatory,
      geoType: _selectedGeoType,
      locationName: locationName?.toString(),
      km: double.tryParse(_kmController.text.trim()),
      transitTime: double.tryParse(_transitTimeController.text.trim()),
      nextLegKm: double.tryParse(_nextLegKmController.text.trim()),
      nextLegTransitTime: double.tryParse(_nextLegTransitTimeController.text.trim()),
    );

    Navigator.of(context).pop();

    SnackbarHelper.showSuccess('Job added successfully');
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.controller.executionPlanRows;
    return CommonFormDialog(
      title: 'Add Job',
      showCloseIcon: true,
      maxWidth: 550,
      showFooter: true,
      showCloseButton: false,
      customActions: [
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFDC2626),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          ),
          child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: _onAdd,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          ),
          child: const Text('Add', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Row 1: Is Linehaul and Job *
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 380;
                return isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 22),
                            child: _buildCheckboxField(
                              label: 'Is Linehaul',
                              value: _isLinehaul,
                              onChanged: _onLinehaulToggled,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildJobDropdown(),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCheckboxField(
                            label: 'Is Linehaul',
                            value: _isLinehaul,
                            onChanged: _onLinehaulToggled,
                          ),
                          const SizedBox(height: 12),
                          _buildJobDropdown(),
                        ],
                      );
              },
            ),
            const SizedBox(height: 12),

            // Mandatory Checkbox
            _buildCheckboxField(
              label: 'Mandatory',
              value: _isMandatory,
              onChanged: (val) => setState(() => _isMandatory = val),
            ),
            const SizedBox(height: 12),

            // Add After Line
            Builder(
              builder: (context) {
                final matchingIndices = _getMatchingLineIndices();
                final currentLineValue = (_selectedLineIndex != null && matchingIndices.contains(_selectedLineIndex))
                    ? _selectedLineIndex
                    : (matchingIndices.isNotEmpty ? matchingIndices.last : null);

                return SearchableDropdown<int>(
                  label: 'Add After Line',
                  hint: matchingIndices.isEmpty ? 'No lines available' : 'Select Line',
                  value: currentLineValue,
                  items: matchingIndices.map((idx) {
                    final r = rows[idx];
                    final seq = r['sequence'] ?? (idx + 1);
                    final subService = (r['subServiceName'] ?? '').toString();
                    final service = (r['serviceName'] ?? '').toString();
                    final job = (r['jobName'] ?? '').toString();
                    final srvPart = subService.isNotEmpty ? subService : service;
                    final label = 'Line ${idx + 1} (Seq $seq): ${srvPart.isNotEmpty ? "$srvPart - " : ""}$job';
                    return SearchableDropdownItem<int>(
                      value: idx,
                      label: label,
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedLineIndex = val);
                    }
                  },
                );
              },
            ),

            // Linehaul fields
            if (_isLinehaul) ...[
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 14),

              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 380;
                  final geoTypeDropdown = SearchableDropdown<String>(
                    label: 'Geo Type',
                    hint: 'Select Geo Type',
                    isRequired: true,
                    value: _selectedGeoType,
                    items: _geoTypes.map((g) => SearchableDropdownItem<String>(value: g, label: g)).toList(),
                    onChanged: (val) {
                      if (val == _selectedGeoType) return;
                      setState(() {
                        _selectedGeoType = val;
                        _selectedLocationId = null;
                        _selectedLocation = null;
                      });
                    },
                  );

                  final isGeoSelected = _selectedGeoType != null && _selectedGeoType!.isNotEmpty;
                  final locationDropdown = LazyMockupSearchableDropdown<String>(
                    key: ValueKey(_selectedGeoType),
                    label: 'Location',
                    hint: isGeoSelected ? 'Select Location' : 'Select Geo Type first',
                    isRequired: true,
                    enabled: isGeoSelected,
                    value: _selectedLocationId,
                    endpoint: _getLocationEndpoint(),
                    optionLabel: _getLocationOptionLabel(),
                    optionValue: 'id',
                    labelField: _getLocationLabelField(),
                    payload: const {},
                    selectedOptionData: _selectedLocation,
                    onChanged: (val) {
                      setState(() {
                        _selectedLocationId = val;
                        if (val == null) {
                          _selectedLocation = null;
                        }
                      });
                    },
                    onOptionSelected: (opt) {
                      if (opt is Map) {
                        setState(() {
                          _selectedLocation = Map<String, dynamic>.from(opt);
                        });
                      }
                    },
                    itemBuilder: _selectedGeoType == 'City'
                        ? (context, item, isSelected) {
                            final cName = (item['name'] ?? '').toString();
                            final cCode = (item['cityCode'] ?? '').toString();
                            final label = cCode.isNotEmpty ? '$cName ($cCode)' : cName;
                            return Text(
                              label,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              ),
                            );
                          }
                        : null,
                  );

                  return isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: geoTypeDropdown),
                            const SizedBox(width: 12),
                            Expanded(child: locationDropdown),
                          ],
                        )
                      : Column(
                          children: [
                            geoTypeDropdown,
                            const SizedBox(height: 12),
                            locationDropdown,
                          ],
                        );
                },
              ),
              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _kmController,
                      label: 'KM',
                      isRequired: true,
                      hintText: 'Enter KM',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      controller: _transitTimeController,
                      label: 'Transit Time',
                      isRequired: true,
                      hintText: 'Enter Transit Time',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _nextLegKmController,
                      label: 'Next Leg KM',
                      isRequired: true,
                      hintText: 'Enter Next Leg KM',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      controller: _nextLegTransitTimeController,
                      label: 'Next Leg Transit Time',
                      isRequired: true,
                      hintText: 'Enter Transit Time',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildJobDropdown() {
    return SearchableDropdown<String>(
      key: ValueKey('job_dropdown_${_isLinehaul}'),
      label: 'Job',
      hint: 'Select a job',
      isRequired: true,
      isLoading: _isLoadingJobs,
      value: _selectedJobId,
      items: _jobDropdownItems,
      onChanged: (val) {
        setState(() {
          _selectedJobId = val;
          _selectedJob = _allJobs.firstWhereOrNull((j) => j['id']?.toString() == val);
          if (_selectedJob != null) {
            _isMandatory = _selectedJob!['mandatory'] == true;
          }
        });
      },
    );
  }

  Widget _buildCheckboxField({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: value,
                onChanged: (v) => onChanged(v ?? false),
                activeColor: colorScheme.primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                side: BorderSide(color: Colors.grey.shade400, width: 1.5),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onGoToBasicInfo;

  const _EmptyState({required this.onGoToBasicInfo});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                Icons.miscellaneous_services_outlined,
                size: 56,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No Services Selected',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Fill Basic Info and select additional services to build the execution plan.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onGoToBasicInfo,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go to Basic Info'),
            ),
          ],
        ),
      ),
    );
  }
}


class _ExecutionPlanTable extends StatelessWidget {
  final CnFormController controller;
  final Function(String, List) onShowTasks;
  final Function(int) onAddJobAfterLine;

  const _ExecutionPlanTable({
    required this.controller,
    required this.onShowTasks,
    required this.onAddJobAfterLine,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Obx(() {
      final rows = controller.executionPlanRows;
      final selectedIndex = controller.selectedExecutionRowIndex.value;

      final table = DataTable(
        headingRowColor: WidgetStatePropertyAll(
          scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        ),
        showBottomBorder: true,
        columns: const [
          DataColumn(label: Text('Sl.')),
          DataColumn(label: Text('Service')),
          DataColumn(label: Text('SubService')),
          DataColumn(label: Text('Job')),
          DataColumn(label: Text('Job Type')),
          DataColumn(label: Text('Leg Behaviour')),
          DataColumn(label: Text('Job Location')),
          DataColumn(label: Text('From')),
          DataColumn(label: Text('To')),
          DataColumn(label: Text('Mode')),
          DataColumn(label: Text('Transit Time')),
          DataColumn(label: Text('Distance')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Mandatory')),
          DataColumn(label: Text('Actions')),
        ],
        rows: List.generate(rows.length, (i) {
          final r = rows[i];
          final selected = selectedIndex == i;
          final service = (r['serviceName'] ?? '').toString();
          final subService = (r['subServiceName'] ?? '').toString();
          final job = (r['jobName'] ?? '').toString();
          final jobType = (r['jobType'] ?? '').toString();
          final legBehavior = (r['legBehavior'] ?? '').toString();
          final jobLocation = (r['jobLocation'] ?? '').toString();
          final from = (r['from'] ?? '').toString();
          final to = (r['to'] ?? '').toString();
          final mode = (r['mode'] ?? '').toString();
          final transitTime = (r['transitTime'] ?? 0).toString();
          final distance = (r['distance'] ?? 0).toString();
          final status = (r['status'] ?? (i == 0 ? 'Due' : 'Not_Due')).toString();
          final mandatory = r['mandatory'] == true;
          final isUserAdded = r['isUserAdded'] == true;
          final tasks = (r['bookingTask'] as List?) ?? [];

          return DataRow(
            selected: selected,
            onSelectChanged: (_) {
              if (selected) {
                controller.selectExecutionRow(null);
              } else {
                controller.selectExecutionRow(i);
              }
            },
            color: selected
                ? WidgetStatePropertyAll(scheme.primary.withValues(alpha: 0.08))
                : null,
            cells: [
              DataCell(Text('${i + 1}')),
              DataCell(_TableText(service)),
              DataCell(_TableText(subService)),
              DataCell(_TableText(job.isEmpty ? '-' : job)),
              DataCell(_TableText(jobType.isEmpty ? '-' : jobType)),
              DataCell(_TableText(legBehavior.isEmpty ? '-' : legBehavior)),
              DataCell(_TableText(jobLocation.isEmpty ? '-' : jobLocation)),
              DataCell(_TableText(from.isEmpty ? '-' : from)),
              DataCell(_TableText(to.isEmpty ? '-' : to)),
              DataCell(_TableText(mode.isEmpty ? '-' : mode)),
              DataCell(Text(transitTime)),
              DataCell(Text(distance)),
              DataCell(CommonCardBadge.status(status)),
              DataCell(
                Text(
                  mandatory ? 'Yes' : 'No',
                  style: TextStyle(
                    color: mandatory ? scheme.primary : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (tasks.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () => onShowTasks(job, tasks),
                        icon: const Icon(Icons.checklist, size: 14),
                        label: Text('Task(${tasks.length})', style: const TextStyle(fontSize: 11)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    IconButton(
                      onPressed: () => onAddJobAfterLine(i),
                      icon: const Icon(Icons.add_circle, size: 20, color: Color(0xFFF59E0B)),
                      tooltip: 'Add Job After Line',
                    ),
                    IconButton(
                      onPressed: () => controller.removeExecutionJob(i),
                      icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                      tooltip: 'Remove',
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      );

      return SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 1200),
            child: table,
          ),
        ),
      );
    });
  }
}

class _TableText extends StatelessWidget {
  final String text;
  const _TableText(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text.isEmpty ? '-' : text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

class _ExecutionPlanCards extends StatelessWidget {
  final CnFormController controller;
  final Function(String, List) onShowTasks;
  final Function(int) onAddJobAfterLine;

  const _ExecutionPlanCards({
    required this.controller,
    required this.onShowTasks,
    required this.onAddJobAfterLine,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Obx(() {
      final rows = controller.executionPlanRows;
      final selectedIndex = controller.selectedExecutionRowIndex.value;

      return Theme(
        data: theme.copyWith(
          canvasColor: Colors.transparent,
          shadowColor: Colors.transparent,
        ),
        child: ReorderableListView.builder(
          buildDefaultDragHandles: false,
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
          itemCount: rows.length,
          onReorder: (oldIndex, newIndex) {
            controller.reorderExecutionPlanRows(oldIndex, newIndex);
          },
          proxyDecorator: (child, index, animation) {
            return AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                return Material(
                  elevation: 6,
                  color: Colors.transparent,
                  shadowColor: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                  child: child,
                );
              },
              child: child,
            );
          },
          itemBuilder: (context, i) {
            final r = rows[i];
            final selected = selectedIndex == i;

            final service = (r['serviceName'] ?? '').toString();
            final subService = (r['subServiceName'] ?? '').toString();
            final job = (r['jobName'] ?? '').toString();
            final jobType = (r['jobType'] ?? '').toString();
            final legBehavior = (r['legBehavior'] ?? '').toString();
            final jobLocation = (r['jobLocation'] ?? '').toString();
            final from = (r['from'] ?? '').toString();
            final to = (r['to'] ?? '').toString();
            final mode = (r['mode'] ?? '').toString();
            final transitTime = (r['transitTime'] ?? 0).toString();
            final distance = (r['distance'] ?? 0).toString();
            final status = (r['status'] ?? (i == 0 ? 'Due' : 'Not_Due')).toString();
            final mandatory = r['mandatory'] == true;
            final isUserAdded = r['isUserAdded'] == true;
            final tasks = (r['bookingTask'] as List?) ?? [];

            final subtitleText = [service, subService]
                .where((e) => e.trim().isNotEmpty)
                .join(' • ');

            return Padding(
              key: ValueKey(r['_clientKey'] ??= '${identityHashCode(r)}_${r['id'] ?? ''}_${r['jobName'] ?? ''}'),
              padding: const EdgeInsets.only(bottom: 12),
              child: ReorderableDelayedDragStartListener(
                index: i,
                child: CommonItemCard(
                  index: i + 1,
                  title: job.isEmpty ? '-' : job,
                  subtitle: subtitleText.isNotEmpty ? subtitleText : null,
                  onTap: () {
                    if (selected) {
                      controller.selectExecutionRow(null);
                    } else {
                      controller.selectExecutionRow(i);
                    }
                  },
                  border: selected
                      ? Border.all(color: scheme.primary, width: 1.5)
                      : null,
                  actions: [
                    CommonCardBadge.status(status),
                    const SizedBox(width: 6),
                    Tooltip(
                      message: 'Add Job After Line',
                      child: CommonItemCardIconButton(
                        icon: Icons.add,
                        backgroundColor: const Color(0xFFF59E0B),
                        iconColor: Colors.white,
                        onTap: () => onAddJobAfterLine(i),
                      ),
                    ),
                    const SizedBox(width: 6),
                    CommonItemCardIconButton.delete(
                      onTap: () => controller.removeExecutionJob(i),
                    ),
                    const SizedBox(width: 6),
                    ReorderableDragStartListener(
                      index: i,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.drag_indicator_rounded,
                          size: 18,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                  bodyPadding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Route details if from or to is present
                      if (from.isNotEmpty || to.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              if (from.isNotEmpty)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.trip_origin, size: 14, color: Colors.green),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'From: $from',
                                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ],
                                ),
                              if (from.isNotEmpty && to.isNotEmpty)
                                const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Icon(Icons.more_vert, size: 12, color: Colors.grey),
                                  ),
                                ),
                              if (to.isNotEmpty)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.location_on, size: 14, color: Colors.red),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'To: $to',
                                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ],
                                ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  if (mode.isNotEmpty)
                                    Text('Mode: $mode', style: theme.textTheme.labelSmall),
                                  if (distance != '0')
                                    Text('Dist: $distance km', style: theme.textTheme.labelSmall),
                                  if (transitTime != '0')
                                    Text('Transit: $transitTime hrs', style: theme.textTheme.labelSmall),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Badges row & Tasks Action
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (jobType.isNotEmpty) _buildJobTypeBadge(jobType),
                                if (legBehavior.isNotEmpty) _buildLegBehaviorBadge(legBehavior),
                                if (jobLocation.isNotEmpty) _buildLocationBadge(jobLocation),
                                _buildMandatoryBadge(mandatory),
                                if (isUserAdded) _buildUserAddedBadge(),
                              ],
                            ),
                          ),
                          if (tasks.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () => onShowTasks(job, tasks),
                              icon: const Icon(Icons.checklist, size: 15),
                              label: Text('Tasks (${tasks.length})', style: const TextStyle(fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  static Widget _buildJobTypeBadge(String jobType) {
    final clean = jobType.trim();
    final isTransport = clean.toUpperCase().contains('TRANSPORT') && !clean.toUpperCase().contains('NON');
    final label = clean.replaceAll('_', ' ').toUpperCase();
    return CommonCardBadge.dot(
      label: label,
      color: isTransport ? const Color(0xFF1D4ED8) : const Color(0xFF7C3AED),
    );
  }

  static Widget _buildLegBehaviorBadge(String leg) {
    final upper = leg.trim().toUpperCase();
    Color color;
    if (upper.contains('PICKUP')) {
      color = const Color(0xFF047857);
    } else if (upper.contains('LINEHAUL')) {
      color = const Color(0xFF4338CA);
    } else if (upper.contains('DELIVERY')) {
      color = const Color(0xFFC2410C);
    } else {
      color = const Color(0xFF0F766E);
    }
    return CommonCardBadge.dot(
      label: upper,
      color: color,
    );
  }

  static Widget _buildLocationBadge(String loc) {
    final upper = loc.trim().toUpperCase();
    Color color;
    if (upper.contains('DELIVERY')) {
      color = const Color(0xFFC2410C);
    } else if (upper.contains('PICKUP')) {
      color = const Color(0xFF047857);
    } else {
      color = const Color(0xFF0284C7);
    }
    return CommonCardBadge.dot(
      label: 'LOC: $upper',
      color: color,
    );
  }

  static Widget _buildMandatoryBadge(bool mandatory) {
    return CommonCardBadge.dot(
      label: mandatory ? 'MANDATORY' : 'OPTIONAL',
      color: mandatory ? const Color(0xFFDC2626) : const Color(0xFF64748B),
    );
  }

  static Widget _buildUserAddedBadge() {
    return CommonCardBadge.dot(
      label: 'USER ADDED',
      color: const Color(0xFF0D9488),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  final String label;
  final String value;

  const _ReadOnlyField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      child: Text(
        value.isEmpty ? '-' : value,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MiniMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 5),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
