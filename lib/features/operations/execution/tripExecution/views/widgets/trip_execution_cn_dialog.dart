import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../../controllers/trip_execution_detail_controller.dart';
import '../../models/trip_execution_detail_model.dart';
import 'trip_deps_incident_dialog.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';

class TripExecutionCnDialog extends StatefulWidget {
  final TripRouteSegmentItem segment;
  final TripConsignmentItem? consignment;
  final List<TripGhuExecutionItem>? scannedGhus;
  final String? eventType; // 'LOAD' or 'UNLOAD'
  final TripExecutionDetailController? controller;

  const TripExecutionCnDialog({
    super.key,
    required this.segment,
    this.consignment,
    this.scannedGhus,
    this.eventType,
    this.controller,
  }) : assert(consignment != null || scannedGhus != null, 'Either consignment or scannedGhus must be provided');

  @override
  State<TripExecutionCnDialog> createState() => _TripExecutionCnDialogState();
}

class _DialogGhuItem {
  final String id;
  final String cnId;
  final String cnNumber;
  final String ghuNumber;
  final String ghuName;
  final String type;
  bool isSelected;
  final bool isCompleted;

  _DialogGhuItem({
    required this.id,
    this.cnId = '',
    required this.cnNumber,
    required this.ghuNumber,
    required this.ghuName,
    required this.type,
    this.isSelected = true,
    this.isCompleted = false,
  });
}

class _ExtraGhuItem {
  final TextEditingController serialController;
  GhuOptionItem? selectedGhu;
  final String cnId;
  final String cnNumber;

  _ExtraGhuItem({
    required this.cnId,
    required this.cnNumber,
    this.selectedGhu,
    String initialSerial = '',
  }) : serialController = TextEditingController(text: initialSerial);

  void dispose() {
    serialController.dispose();
  }
}

class _TripExecutionCnDialogState extends State<TripExecutionCnDialog> {
  TripExecutionDetailController get _controller {
    if (widget.controller != null) return widget.controller!;
    final tag = widget.segment.tripId.isNotEmpty
        ? widget.segment.tripId
        : (Get.arguments is Map ? Get.arguments['tag'] : null);
    if (tag != null && Get.isRegistered<TripExecutionDetailController>(tag: tag)) {
      return Get.find<TripExecutionDetailController>(tag: tag);
    }
    return Get.find<TripExecutionDetailController>();
  }

  final _remarkController = TextEditingController();
  final _selectedQtyController = TextEditingController();
  final _ghuScrollController = ScrollController();
  late DateTime _selectedDate;
  late List<_DialogGhuItem> _ghus;
  final List<_ExtraGhuItem> _extraGhus = [];
  List<GhuOptionItem> _ghuOptions = [];
  bool _selectAll = true;
  late int _totalQty;
  String? _selectedBayId;

  bool get isLoad {
    if (widget.eventType != null) {
      return widget.eventType!.toUpperCase() == 'LOAD';
    }
    if (widget.consignment != null) {
      return widget.consignment!.isLoad;
    }
    if (widget.scannedGhus != null && widget.scannedGhus!.isNotEmpty) {
      return widget.scannedGhus!.first.isLoad;
    }
    return true;
  }

  bool get _isDelivery {
    // 1. Check consignment rawData
    if (widget.consignment?.rawData is Map) {
      final raw = widget.consignment!.rawData as Map;
      final leg = (raw['legBehavior'] ?? raw['leg_behavior'])?.toString().trim().toLowerCase();
      if (leg == 'delivery') return true;
      if (raw['job'] is Map) {
        final jobLeg = (raw['job']['legBehavior'] ?? raw['job']['jobType'])?.toString().trim().toLowerCase();
        if (jobLeg == 'delivery') return true;
      }
    }

    // 2. Check scanned GHUs
    if (widget.scannedGhus != null && widget.scannedGhus!.isNotEmpty) {
      for (final g in widget.scannedGhus!) {
        if (g.consignment.rawData is Map) {
          final raw = g.consignment.rawData as Map;
          final leg = (raw['legBehavior'] ?? raw['leg_behavior'])?.toString().trim().toLowerCase();
          if (leg == 'delivery') return true;
        }
      }
    }

    // 3. Check route segment rawJson
    final segRaw = widget.segment.rawJson;
    final segLeg = (segRaw['legBehavior'] ?? segRaw['leg_behavior'])?.toString().trim().toLowerCase();
    if (segLeg == 'delivery') return true;
    if (segRaw['bookingJob'] is Map) {
      final jLeg = (segRaw['bookingJob']['legBehavior'] ?? segRaw['bookingJob']['jobType'])?.toString().trim().toLowerCase();
      if (jLeg == 'delivery') return true;
    }
    if (segRaw['job'] is Map) {
      final jLeg = (segRaw['job']['legBehavior'] ?? segRaw['job']['jobType'])?.toString().trim().toLowerCase();
      if (jLeg == 'delivery') return true;
    }

    // 4. Check trip detail
    final detail = _controller.tripDetail.value;
    if (detail != null) {
      final raw = detail.rawJson;
      final tripLeg = raw['legBehavior'] ?? raw['leg_behavior'];
      if (tripLeg is String && tripLeg.trim().toLowerCase() == 'delivery') {
        return true;
      }
      if (tripLeg is List && tripLeg.length == 1 && tripLeg.first.toString().trim().toLowerCase() == 'delivery') {
        return true;
      }

      // Check bookingJobs in trip detail
      final bookingJobs = raw['bookingJobs'];
      if (bookingJobs is List) {
        final mapJobs = bookingJobs.whereType<Map>().toList();
        if (mapJobs.isNotEmpty && mapJobs.every((j) => (j['legBehavior'] ?? j['jobType'])?.toString().trim().toLowerCase() == 'delivery')) {
          return true;
        }
        for (final job in mapJobs) {
          final jobLeg = (job['legBehavior'] ?? job['jobType'])?.toString().trim().toLowerCase();
          if (jobLeg == 'delivery') {
            if (mapJobs.length == 1) return true;
            final cns = job['consignments'] ?? job['cns'] ?? job['consignmentNumbers'];
            if (cns is List && widget.consignment != null) {
              if (cns.any((c) => c.toString() == widget.consignment!.cnNumber || (c is Map && c['cnNumber'] == widget.consignment!.cnNumber))) {
                return true;
              }
            }
            final segId = job['routeSegmentId'] ?? job['segmentId'];
            if (segId != null && segId.toString() == widget.segment.id) {
              return true;
            }
          }
        }
      }
    }

    return false;
  }

  bool get _shouldShowBay => !isLoad && !_isDelivery;

  String get _branchName {
    String name = '';
    final raw = widget.segment.rawJson;

    // 1. Check segment branch object
    if (raw['branch'] is Map) {
      name = (raw['branch']['branchName'] ?? raw['branch']['name'])?.toString() ?? '';
    }

    // 2. Check segment toLocation
    if (name.isEmpty && widget.segment.toLocation is Map) {
      name = (widget.segment.toLocation['branchName'] ??
          widget.segment.toLocation['branch']?['branchName'] ??
          widget.segment.toLocation['name'] ??
          widget.segment.toLocation['nameCode'])?.toString() ?? '';
    }

    // 3. Check segment fromLocation
    if (name.isEmpty && widget.segment.fromLocation is Map) {
      name = (widget.segment.fromLocation['branchName'] ??
          widget.segment.fromLocation['branch']?['branchName'] ??
          widget.segment.fromLocation['name'] ??
          widget.segment.fromLocation['nameCode'])?.toString() ?? '';
    }

    // 4. Check raw['location']
    if (name.isEmpty && raw['location'] != null) {
      name = raw['location'].toString();
    }

    // 5. Check widget.segment.location
    if (name.isEmpty || name.toLowerCase() == 'segment') {
      name = widget.segment.location;
    }

    // Clean sequence prefix like "1. ", "2. ", "3. "
    name = name.replaceAll(RegExp(r'^\d+\.\s*'), '').trim();

    // Match well-known branch names
    final lower = name.toLowerCase();
    if (lower.contains('gurgaon') || lower.contains('ggn')) {
      return 'Gurgaon';
    }
    if (lower.contains('jaipur')) {
      return 'Jaipur';
    }
    if (lower.contains('delhi')) {
      return 'Delhi';
    }

    // Clean "Hub", "Branch", parentheses
    name = name.replaceAll(RegExp(r'\s*-\s*Hub', caseSensitive: false), '');
    name = name.replaceAll(RegExp(r'\s+Hub\b', caseSensitive: false), '');
    name = name.replaceAll(RegExp(r'\s*-\s*Branch', caseSensitive: false), '');
    name = name.replaceAll(RegExp(r'\s+Branch\b', caseSensitive: false), '');
    name = name.replaceAll(RegExp(r'\s*\([^)]*\)'), '').trim();

    if (name.isEmpty || name.toLowerCase() == 'segment') {
      for (final s in _controller.routeSegments) {
        final sLoc = s.location.replaceAll(RegExp(r'^\d+\.\s*'), '').trim();
        if (sLoc.isNotEmpty && sLoc.toLowerCase() != 'segment') {
          if (sLoc.toLowerCase().contains('gurgaon') || sLoc.toLowerCase().contains('ggn')) return 'Gurgaon';
          if (sLoc.toLowerCase().contains('jaipur')) return 'Jaipur';
          if (sLoc.toLowerCase().contains('delhi')) return 'Delhi';
          return sLoc;
        }
      }
      return 'Gurgaon';
    }

    return name;
  }

  Map<String, dynamic> get _bayPayload {
    final bName = _branchName.isNotEmpty ? _branchName : 'Gurgaon';
    return {
      "sortOrder": "asc",
      "sortBy": "branch.branchName",
      "search": "",
      "select": {
        "id": true,
        "bayNumber": true,
        "branch": {
          "select": {
            "id": true,
            "branchCode": true,
            "branchName": true,
            "bayNumber": true,
          }
        }
      },
      "filters": {
        "branch": {
          "branchName": bName,
        }
      },
      "page": 1,
      "limit": 10,
    };
  }

  String get dialogTitle {
    final actionLabel = isLoad ? 'Load' : 'Unload';
    if (widget.scannedGhus != null) {
      return actionLabel;
    }
    return '$actionLabel - ${widget.consignment?.cnNumber ?? ""}';
  }

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();

    if (widget.scannedGhus != null) {
      _ghus = widget.scannedGhus!.map((g) {
        return _DialogGhuItem(
          id: g.ghu.id,
          cnId: g.consignment.effectiveCnId,
          cnNumber: g.cnNumber,
          ghuNumber: g.displayGhuNumber != '—' ? g.displayGhuNumber : g.ghuNumber,
          ghuName: g.displayGhuName,
          type: g.type,
          isSelected: true,
        );
      }).toList();
      _totalQty = _ghus.length;
      _selectedQtyController.text = '$_totalQty';
      _selectAll = _ghus.isNotEmpty;
    } else if (widget.consignment != null) {
      final cn = widget.consignment!;
      final effectiveCid = cn.effectiveCnId;
      if (cn.ghus.isNotEmpty) {
        final segGhus = widget.segment.ghuItems
            .where((item) => item.cnNumber.trim().toUpperCase() == cn.cnNumber.trim().toUpperCase())
            .toList();
        _ghus = cn.ghus.asMap().entries.map((entry) {
          final idx = entry.key;
          final g = entry.value;
          final isAlreadyDone = idx < segGhus.length && segGhus[idx].isCompleted;
          return _DialogGhuItem(
            id: g.id,
            cnId: effectiveCid,
            cnNumber: cn.cnNumber,
            ghuNumber: g.ghuNumber.isNotEmpty ? g.ghuNumber : '—',
            ghuName: g.ghuName.isNotEmpty ? g.ghuName : 'Standard Package',
            type: g.type,
            isSelected: !isAlreadyDone,
            isCompleted: isAlreadyDone,
          );
        }).toList();
      } else {
        _ghus = [];
      }

      _totalQty = _ghus.isNotEmpty
          ? _ghus.length
          : ((cn.totalPackages is num)
          ? (cn.totalPackages as num).toInt()
          : (int.tryParse(cn.totalPackages?.toString() ?? '') ?? _ghus.length));
      if (_totalQty == 0 && _ghus.isNotEmpty) {
        _totalQty = _ghus.length;
      }

      if (_ghus.isEmpty) {
        final completedQty = _controller.getConsignmentCompletedQty(widget.segment, cn);
        final remainingQty = (_totalQty - completedQty).clamp(0, _totalQty);
        _selectedQtyController.text = remainingQty % 1 == 0
            ? '${remainingQty.toInt()}'
            : '$remainingQty';
        _selectAll = false;
      } else {
        final initialSelectedCount = _ghus.where((g) => g.isSelected && !g.isCompleted).length;
        _selectedQtyController.text = '$initialSelectedCount';
        final pendingGhus = _ghus.where((g) => !g.isCompleted).toList();
        _selectAll = pendingGhus.isNotEmpty && pendingGhus.every((g) => g.isSelected);
      }
    } else {
      _ghus = [];
      _totalQty = 0;
      _selectedQtyController.text = '0';
      _selectAll = false;
    }

    _fetchGhuOptions();
  }

  @override
  void dispose() {
    _remarkController.dispose();
    _selectedQtyController.dispose();
    _ghuScrollController.dispose();
    for (final extra in _extraGhus) {
      extra.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchGhuOptions() async {
    if (isLoad) return;
    try {
      final list = await _controller.fetchGhuOptions();
      if (mounted && list.isNotEmpty) {
        setState(() {
          _ghuOptions = list;
          for (final extra in _extraGhus) {
            if (extra.selectedGhu == null || extra.selectedGhu!.id.isEmpty) {
              final match = _ghuOptions.firstWhereOrNull(
                (o) => o.nameCode.toLowerCase() == (extra.selectedGhu?.nameCode ?? '').toLowerCase(),
              );
              if (match != null) {
                extra.selectedGhu = match;
              }
            }
          }
        });
      }
    } catch (e) {
      debugPrint('Error fetching ghu options: $e');
    }
  }

  _ExtraGhuItem _createDefaultExtraGhu() {
    final effectiveCid = widget.consignment?.effectiveCnId ??
        (_ghus.isNotEmpty ? _ghus.first.cnId : '');
    final cnNum = widget.consignment?.cnNumber ??
        (_ghus.isNotEmpty ? _ghus.first.cnNumber : '');

    GhuOptionItem? defaultOption;
    final defaultName = widget.consignment?.ghuName ??
        (_ghus.isNotEmpty ? _ghus.first.ghuName : '');

    if (_ghuOptions.isNotEmpty) {
      defaultOption = _ghuOptions.firstWhereOrNull(
        (opt) =>
            opt.nameCode.toLowerCase() == defaultName.toLowerCase() ||
            (defaultName.isNotEmpty && opt.nameCode.toLowerCase().contains(defaultName.toLowerCase())),
      ) ?? _ghuOptions.first;
    }

    if (defaultOption == null) {
      final fallbackId = _ghus.isNotEmpty && _ghus.first.id.isNotEmpty
          ? _ghus.first.id
          : (widget.consignment?.rawData is Map
              ? (widget.consignment!.rawData['ghuId'] ?? '').toString()
              : '');
      defaultOption = GhuOptionItem(
        id: fallbackId,
        code: '',
        nameCode: defaultName.isNotEmpty ? defaultName : 'Cartoon Box (GHU002)',
      );
    }

    return _ExtraGhuItem(
      cnId: effectiveCid,
      cnNumber: cnNum,
      selectedGhu: defaultOption,
    );
  }

  void _onSelectedQtyChanged(String val) {
    if (isLoad) return;
    final newQty = int.tryParse(val.trim());
    if (newQty == null) return;

    if (newQty > _totalQty) {
      final extraNeeded = newQty - _totalQty;
      if (_extraGhus.length < extraNeeded) {
        final toAdd = extraNeeded - _extraGhus.length;
        for (int i = 0; i < toAdd; i++) {
          _extraGhus.add(_createDefaultExtraGhu());
        }
      } else if (_extraGhus.length > extraNeeded) {
        while (_extraGhus.length > extraNeeded) {
          final removed = _extraGhus.removeLast();
          removed.dispose();
        }
      }
    } else {
      for (final e in _extraGhus) {
        e.dispose();
      }
      _extraGhus.clear();
    }
    setState(() {});
  }

  void _removeExtraGhu(int index) {
    if (index >= 0 && index < _extraGhus.length) {
      final removed = _extraGhus.removeAt(index);
      removed.dispose();
      final newQty = _totalQty + _extraGhus.length;
      _selectedQtyController.text = '$newQty';
      setState(() {});
    }
  }

  void _toggleSelectAll(bool value) {
    setState(() {
      _selectAll = value;
      for (var g in _ghus) {
        if (!g.isCompleted) g.isSelected = value;
      }
      final count = _ghus.where((g) => g.isSelected && !g.isCompleted).length + _extraGhus.length;
      _selectedQtyController.text = '$count';
    });
  }

  void _toggleGhu(_DialogGhuItem ghu, bool value) {
    if (ghu.isCompleted) return;
    setState(() {
      ghu.isSelected = value;
      final count = _ghus.where((g) => g.isSelected && !g.isCompleted).length + _extraGhus.length;
      _selectedQtyController.text = '$count';
      final pendingGhus = _ghus.where((g) => !g.isCompleted).toList();
      _selectAll = pendingGhus.isNotEmpty && pendingGhus.every((g) => g.isSelected);
    });
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(now) ? now : _selectedDate,
      firstDate: now.subtract(const Duration(days: 90)),
      lastDate: now.add(const Duration(days: 1)),
    );
    if (date != null) {
      if (!mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      if (time != null) {
        setState(() {
          _selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
        });
      }
    }
  }

  Future<void> _save() async {
    // Validate Extra GHUs if any
    if (_extraGhus.isNotEmpty) {
      for (int i = 0; i < _extraGhus.length; i++) {
        final extra = _extraGhus[i];
        if (extra.serialController.text.trim().isEmpty) {
          SnackbarHelper.showWarning(
            'Please enter GHU # for extra item +${i + 1}',
            title: 'Missing GHU #',
          );
          return;
        }
        if (extra.selectedGhu == null || extra.selectedGhu!.nameCode.isEmpty) {
          SnackbarHelper.showWarning(
            'Please select GHU Name/Code for extra item +${i + 1}',
            title: 'Missing GHU Type',
          );
          return;
        }
      }
    }

    if (widget.consignment != null && _ghus.isEmpty && _extraGhus.isEmpty) {
      final qtyVal = num.tryParse(_selectedQtyController.text.trim()) ?? 0;
      if (qtyVal <= 0) {
        SnackbarHelper.showWarning(
          'Please enter a quantity greater than 0.',
          title: 'Invalid Quantity',
        );
        return;
      }
      final ok = await _controller.submitCnEvent(
        routeSegmentId: widget.segment.id,
        eventType: isLoad ? 'LOAD' : 'UNLOAD',
        cnNumber: widget.consignment!.cnNumber,
        eventDateTime: _selectedDate,
        qty: qtyVal,
        bayId: _shouldShowBay ? _selectedBayId : null,
        remarks: _remarkController.text,
      );
      if (ok) {
        if (mounted) {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop(true);
          } else if (Navigator.of(context, rootNavigator: true).canPop()) {
            Navigator.of(context, rootNavigator: true).pop(true);
          } else {
            Get.back(closeOverlays: true);
          }
        } else if (Get.isDialogOpen ?? false) {
          Get.back(closeOverlays: true);
        }
      }
      return;
    }

    final selectedItems = _ghus.where((g) => g.isSelected && !g.isCompleted).toList();
    if (selectedItems.isEmpty && _extraGhus.isEmpty) {
      SnackbarHelper.showWarning(
        'Please select at least one GHU to record event.',
        title: 'No Selection',
      );
      return;
    }

    // Build GHUs list
    final List<Map<String, dynamic>> allGhus = [];
    final fallbackCnId = widget.consignment?.effectiveCnId ??
        (_ghus.isNotEmpty ? _ghus.first.cnId : '');
    final fallbackGhuId = widget.consignment?.rawData is Map
        ? (widget.consignment!.rawData['ghuId'] ??
            (widget.consignment!.rawData['ghuDetails'] as List?)?.firstOrNull?['ghuId'])?.toString() ?? ''
        : '';

    for (final g in selectedItems) {
      String gId = g.id.isNotEmpty ? g.id : fallbackGhuId;
      if (gId.isEmpty && _ghuOptions.isNotEmpty) {
        final match = _ghuOptions.firstWhereOrNull((o) => o.nameCode == g.ghuName);
        if (match != null) gId = match.id;
      }
      allGhus.add({
        'cnId': g.cnId.isNotEmpty ? g.cnId : fallbackCnId,
        'ghuId': gId,
        'serialNo': g.ghuNumber,
        'ghuName': g.ghuName,
      });
    }

    for (final extra in _extraGhus) {
      String extraGId = extra.selectedGhu?.id ?? '';
      if (extraGId.isEmpty && _ghuOptions.isNotEmpty) {
        final match = _ghuOptions.firstWhereOrNull((o) => o.nameCode == extra.selectedGhu?.nameCode);
        if (match != null) extraGId = match.id;
      }
      if (extraGId.isEmpty) extraGId = fallbackGhuId;
      allGhus.add({
        'cnId': extra.cnId.isNotEmpty ? extra.cnId : fallbackCnId,
        'ghuId': extraGId,
        'serialNo': extra.serialController.text.trim(),
        'ghuName': extra.selectedGhu?.nameCode ?? '',
      });
    }

    final List<Map<String, dynamic>> batchItems;
    if (widget.scannedGhus != null) {
      final Map<String, List<Map<String, dynamic>>> byCn = {};
      for (int i = 0; i < selectedItems.length; i++) {
        final g = selectedItems[i];
        final ghuMap = allGhus[i];
        byCn.putIfAbsent(g.cnNumber, () => []).add(ghuMap);
      }
      batchItems = byCn.entries.map((entry) => {
        'cnNumber': entry.key,
        'qty': entry.value.length,
        'ghus': entry.value,
      }).toList();
    } else {
      final cnNum = widget.consignment?.cnNumber ??
          (_ghus.isNotEmpty ? _ghus.first.cnNumber : '');
      final totalQty = allGhus.isNotEmpty ? allGhus.length : (selectedItems.length + _extraGhus.length);
      batchItems = [
        {
          'cnNumber': cnNum,
          'qty': totalQty,
          if (allGhus.isNotEmpty) 'ghus': allGhus,
        }
      ];
    }

    final ok = await _controller.submitBatchCnEvents(
      routeSegmentId: widget.segment.id,
      eventType: isLoad ? 'LOAD' : 'UNLOAD',
      eventDateTime: _selectedDate,
      remarks: _remarkController.text,
      items: batchItems,
      bayId: _shouldShowBay ? _selectedBayId : null,
    );
    if (ok) {
      if (mounted) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop(true);
        } else if (Navigator.of(context, rootNavigator: true).canPop()) {
          Navigator.of(context, rootNavigator: true).pop(true);
        } else {
          Get.back(closeOverlays: true);
        }
      } else if (Get.isDialogOpen ?? false) {
        Get.back(closeOverlays: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;
    final actionLabel = isLoad ? 'Load' : 'Unload';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      clipBehavior: Clip.antiAlias,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ─── Dialog Header (Title, Pending Badge, Close (X)) ───────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        dialogTitle,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: const Text(
                        'Pending',
                        style: TextStyle(
                          color: Color(0xFFB45309),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF59E0B),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded, size: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: Color(0xFFE2E8F0)),

              // ─── Form Inputs ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row 1: Start Date * & Remarks
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Start Date *
                        Expanded(
                          child: InkWell(
                            onTap: _pickDateTime,
                            borderRadius: BorderRadius.circular(6),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: '${isLoad ? "Start" : "Unload"} Date *',
                                labelStyle: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                  color: Color(0xFF475569),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                ),
                                suffixIcon: const Icon(
                                  Icons.calendar_month_outlined,
                                  size: 18,
                                  color: Color(0xFF64748B),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                isDense: true,
                              ),
                              child: Text(
                                DateFormat('dd-MMM-yyyy hh:mm a').format(_selectedDate),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1E293B),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Remarks
                        Expanded(
                          child: TextFormField(
                            controller: _remarkController,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                            decoration: InputDecoration(
                              labelText: 'Remarks',
                              hintText: 'Enter Remarks',
                              labelStyle: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: Color(0xFF475569),
                              ),
                              hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Row 2: Total Qty & Selected Qty
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Total Qty (Readonly)
                        Expanded(
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Total Qty',
                              labelStyle: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: Color(0xFF475569),
                              ),
                              fillColor: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              isDense: true,
                            ),
                            child: Text(
                              '$_totalQty',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Selected Qty (Readonly during loading)
                        Expanded(
                          child: TextFormField(
                            controller: _selectedQtyController,
                            readOnly: isLoad,
                            enableInteractiveSelection: !isLoad,
                            keyboardType: TextInputType.number,
                            onChanged: _onSelectedQtyChanged,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isLoad
                                  ? const Color(0xFF475569)
                                  : (isDark ? Colors.white : const Color(0xFF0F172A)),
                            ),
                            decoration: InputDecoration(
                              labelText: 'Selected Qty',
                              labelStyle: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: Color(0xFF475569),
                              ),
                              filled: isLoad,
                              fillColor: isLoad
                                  ? (isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9))
                                  : null,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (_shouldShowBay) ...[
                      const SizedBox(height: 12),
                      LazyMockupSearchableDropdown<String>(
                        label: 'Bay',
                        hint: 'Select Bay',
                        value: _selectedBayId,
                        endpoint: Endpoints.searchBayMaster(),
                        optionLabel: 'bayNumber',
                        optionValue: 'id',
                        labelField: 'bayNumber',
                        isRequired: false,
                        autoSort: false,
                        payload: _bayPayload,
                        responseTransform: (dynamic response) {
                          if (response is Map) {
                            final dynamic dataField = response['data'];
                            List? list;
                            if (dataField is Map) {
                              list = dataField['data'] as List?;
                            } else if (dataField is List) {
                              list = dataField;
                            }
                            if (list != null) {
                              return list.where((item) {
                                if (item is Map) {
                                  final bn = item['bayNumber']?.toString().trim();
                                  return bn != null && bn.isNotEmpty && bn != 'null';
                                }
                                return false;
                              }).toList();
                            }
                          }
                          return [];
                        },
                        onChanged: (val) {
                          setState(() {
                            _selectedBayId = val;
                          });
                        },
                      ),
                    ],

                    if (_ghus.isNotEmpty || widget.scannedGhus != null || _extraGhus.isNotEmpty) ...[
                      const SizedBox(height: 16),

                      // ─── Consignment / Scanned GHU List Header + Select All ────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              widget.scannedGhus != null
                                  ? 'Scanned GHU List'
                                  : (_extraGhus.isNotEmpty
                                      ? 'Consignment GHU List (${_ghus.length} Standard + ${_extraGhus.length} Extra)'
                                      : 'Consignment GHU List'),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : const Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (_ghus.isNotEmpty)
                            InkWell(
                              onTap: () => _toggleSelectAll(!_selectAll),
                              borderRadius: BorderRadius.circular(4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: Checkbox(
                                      value: _selectAll,
                                      onChanged: (val) => _toggleSelectAll(val ?? false),
                                      activeColor: const Color(0xFF6366F1),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Select all',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF1E293B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // ─── Consignment / Scanned GHU Cards List ────────────
                      if (_ghus.isEmpty && _extraGhus.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Text(
                            'No GHUs found.',
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        )
                      else
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: MediaQuery.of(context).size.height * 0.38,
                          ),
                          child: Scrollbar(
                            controller: _ghuScrollController,
                            thumbVisibility: (_ghus.length + _extraGhus.length) > 3,
                            child: SingleChildScrollView(
                              controller: _ghuScrollController,
                              child: Column(
                                children: [
                                  ..._ghus.map((ghu) => _buildGhuCard(ghu, isDark)),
                                  ..._extraGhus.asMap().entries.map((entry) => _buildExtraGhuCard(entry.value, entry.key, isDark)),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],

                    const SizedBox(height: 18),

                    // ─── Buttons: Cancel & Load/Unload ───────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            elevation: 0,
                          ),
                          onPressed: () => Get.back(),
                          icon: const Icon(Icons.close_rounded, size: 15),
                          label: const Text(
                            'Cancel',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Obx(() => ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4F46E5),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                elevation: 0,
                              ),
                              onPressed: _controller.isSavingEvent.value ? null : _save,
                              icon: _controller.isSavingEvent.value
                                  ? const SizedBox(
                                      height: 14,
                                      width: 14,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Icon(Icons.check_rounded, size: 15),
                              label: Text(
                                _controller.isSavingEvent.value ? 'Saving...' : actionLabel,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                              ),
                            )),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExtraGhuCard(_ExtraGhuItem extra, int index, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? const Color(0xFFD97706).withValues(alpha: 0.5) : const Color(0xFFFDE68A),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    '+${index + 1}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF78350F) : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFFFCD34D)),
                    ),
                    child: Text(
                      'Extra',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: isDark ? const Color(0xFFFDE68A) : const Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20, color: Color(0xFFD97706)),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                splashRadius: 18,
                onPressed: () => _removeExtraGhu(index),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 5,
                child: CustomTextField(
                  controller: extra.serialController,
                  hintText: 'Enter GHU #',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 6,
                child: LazyMockupSearchableDropdown<String>(
                  key: ObjectKey(extra),
                  label: '',
                  hint: 'Select GHU',
                  value: extra.selectedGhu?.id,
                  selectedOptionData: extra.selectedGhu != null
                      ? {
                          'id': extra.selectedGhu!.id,
                          'nameCode': extra.selectedGhu!.nameCode,
                        }
                      : null,
                  endpoint: Endpoints.searchGhu(),
                  optionLabel: 'nameCode',
                  optionValue: 'id',
                  labelField: 'nameCode',
                  payload: const {
                    "select": {
                      "ghuCode": {
                        "select": {
                          "itemName": true,
                          "serialNumber": true,
                        }
                      },
                      "id": true,
                      "code": true,
                      "description": true,
                      "nameCode": true,
                      "uom": true,
                    }
                  },
                  onChanged: (val) {
                    if (val == null) {
                      setState(() {
                        extra.selectedGhu = null;
                      });
                    }
                  },
                  onOptionSelected: (data) {
                    if (data is Map) {
                      final ghu = GhuOptionItem.fromJson(Map<String, dynamic>.from(data));
                      setState(() {
                        extra.selectedGhu = ghu;
                      });
                    } else {
                      setState(() {
                        extra.selectedGhu = null;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGhuCard(_DialogGhuItem ghu, bool isDark) {
    final isSelected = ghu.isSelected;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark
            ? (ghu.isCompleted ? const Color(0xFF064E3B).withValues(alpha: 0.2) : (isSelected ? const Color(0xFF1E293B) : const Color(0xFF0F172A)))
            : (ghu.isCompleted ? const Color(0xFFF0FDF4) : (isSelected ? const Color(0xFFF5F3FF) : Colors.white)),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: ghu.isCompleted ? const Color(0xFF86EFAC) : (isSelected
              ? const Color(0xFF6366F1)
              : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0))),
          width: (isSelected || ghu.isCompleted) ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: ghu.isCompleted ? null : () => _toggleGhu(ghu, !ghu.isSelected),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Checkbox + CN Number + Type Badge + Action Warning
                Row(
                  children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: Checkbox(
                        value: ghu.isCompleted ? true : ghu.isSelected,
                        onChanged: ghu.isCompleted ? null : (val) => _toggleGhu(ghu, val ?? false),
                        activeColor: ghu.isCompleted ? const Color(0xFF16A34A) : const Color(0xFF6366F1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ghu.cnNumber,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0284C7),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Type badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Text(
                        ghu.type,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1D4ED8),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (ghu.isCompleted) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFF86EFAC)),
                        ),
                        child: Text(
                          isLoad ? 'Loaded' : 'Unloaded',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF15803D),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    // Amber Warning Action Button (DEPS Incident)
                    InkWell(
                      onTap: () {
                        final effectiveCnId = ghu.cnId.isNotEmpty
                            ? ghu.cnId
                            : (widget.consignment?.effectiveCnId ?? '');
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (ctx) => TripDepsIncidentDialog(
                            cnId: effectiveCnId,
                            docNumber: ghu.cnNumber,
                            packageNumber: (ghu.ghuNumber.isNotEmpty && ghu.ghuNumber != '—' && ghu.ghuNumber != '-')
                                ? ghu.ghuNumber
                                : (widget.consignment?.effectiveGhuNumber ?? ''),
                            damagePurpose: isLoad ? 'loading' : 'receipt',
                            controller: _controller,
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.warning_amber_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                ),

                // Details Row: GHU # & GHU Name/Code
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'GHU #',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ghu.ghuNumber,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'GHU NAME / CODE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ghu.ghuName,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF334155),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
