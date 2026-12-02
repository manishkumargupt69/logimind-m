import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import '../../controllers/trip_execution_detail_controller.dart';
import '../../models/trip_execution_detail_model.dart';
import 'trip_ghu_scanner_sheet.dart';

class TripTranshipmentDialog extends StatefulWidget {
  final String tripId;
  final String tripNumber;
  final TripRouteSegmentItem segment;
  final TripExecutionDetailController controller;
  final VoidCallback? onSuccess;

  const TripTranshipmentDialog({
    super.key,
    required this.tripId,
    required this.tripNumber,
    required this.segment,
    required this.controller,
    this.onSuccess,
  });

  @override
  State<TripTranshipmentDialog> createState() => _TripTranshipmentDialogState();
}

class _TripTranshipmentDialogState extends State<TripTranshipmentDialog> {
  // Form Controllers
  late final TextEditingController _toLocationController;
  late final TextEditingController _kmController;
  late final TextEditingController _dateTimeController;
  late final TextEditingController _remarksController;

  // Selected values
  String? _fromCity;
  String? _selectedOwnershipType = 'All';
  String? _selectedVehicleId;
  String? _selectedVehicleNumber;
  String? _selectedDriverId;
  String? _selectedDriverName;
  String? _selectedReason;
  DateTime _transhipmentDateTime = DateTime.now();

  // GHU Lists
  late List<TripGhuExecutionItem> _balanceGhuList;
  final Set<String> _selectedBalanceKeys = <String>{};

  final List<TripGhuExecutionItem> _shiftedGhuList = <TripGhuExecutionItem>[];
  final Set<String> _selectedShiftedKeys = <String>{};

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initBalanceGhus();

    // Destination Location
    final destination = _resolveToLocation();
    _toLocationController = TextEditingController(text: destination);

    _kmController = TextEditingController(text: _resolveInitialKm());
    _remarksController = TextEditingController();
    _dateTimeController = TextEditingController(
      text: DateFormat('dd-MMM-yyyy hh:mm a').format(_transhipmentDateTime),
    );
  }

  TripRouteSegmentItem get currentSegment {
    final match = widget.controller.routeSegments.firstWhere(
      (s) => s.id == widget.segment.id || s.sequence == widget.segment.sequence,
      orElse: () => widget.segment,
    );
    return match;
  }

  TripRouteSegmentItem? get nextSegment {
    final segments = widget.controller.routeSegments;
    if (segments.isEmpty) return null;
    final currentSeq = currentSegment.sequence;

    // 1. Next segment by sequence
    final remaining = segments.where((s) => s.sequence > currentSeq).toList();
    if (remaining.isNotEmpty) {
      remaining.sort((a, b) => a.sequence.compareTo(b.sequence));
      return remaining.first;
    }

    // 2. Next segment by index in list
    final idx = segments.indexWhere((s) => s.id == currentSegment.id || s.sequence == currentSegment.sequence);
    if (idx >= 0 && idx + 1 < segments.length) {
      return segments[idx + 1];
    }

    return null;
  }

  void _initBalanceGhus() {
    final List<TripGhuExecutionItem> loadedGhus = [];
    final allSegments = widget.controller.routeSegments.isNotEmpty
        ? widget.controller.routeSegments
        : [widget.segment];
    final activeSegment = currentSegment;
    final currentSeq = activeSegment.sequence;

    // 1. Identify all CN numbers that have been UNLOADED at or before currentSeq
    final Set<String> unloadedCnNumbers = {};
    for (final seg in allSegments) {
      if (seg.sequence <= currentSeq) {
        for (final ev in seg.operationEvents) {
          if (ev.eventType.toUpperCase() == 'UNLOAD' &&
              ev.cnNumber != null &&
              ev.cnNumber!.trim().isNotEmpty) {
            unloadedCnNumbers.add(ev.cnNumber!.trim().toUpperCase());
          }
        }
      }
    }

    // 2. Identify all GHUs from consignments that have been LOADED at or before currentSeq
    // and have NOT been unloaded yet
    for (final seg in allSegments) {
      if (seg.sequence < currentSeq) {
        // Earlier segments: if segment departed or load event recorded
        for (final ghu in seg.ghuItems) {
          if (ghu.isLoad) {
            final isLoaded = seg.hasDeparted ||
                seg.operationEvents.any((ev) =>
                    ev.cnNumber?.trim().toUpperCase() == ghu.cnNumber.trim().toUpperCase() &&
                    ev.eventType.toUpperCase() == 'LOAD');
            if (isLoaded && !unloadedCnNumbers.contains(ghu.cnNumber.trim().toUpperCase())) {
              if (!loadedGhus.any((x) => x.uniqueKey == ghu.uniqueKey)) {
                loadedGhus.add(ghu);
              }
            }
          }
        }
      } else if (seg.sequence == currentSeq) {
        // Current segment:
        // Load items: MUST have been loaded (has LOAD event in operationEvents / isCompleted)
        for (final ghu in seg.ghuItems) {
          if (ghu.isLoad) {
            final isLoaded = ghu.isCompleted ||
                seg.operationEvents.any((ev) =>
                    ev.cnNumber?.trim().toUpperCase() == ghu.cnNumber.trim().toUpperCase() &&
                    ev.eventType.toUpperCase() == 'LOAD');
            if (isLoaded && !unloadedCnNumbers.contains(ghu.cnNumber.trim().toUpperCase())) {
              if (!loadedGhus.any((x) => x.uniqueKey == ghu.uniqueKey)) {
                loadedGhus.add(ghu);
              }
            }
          } else if (ghu.isUnload) {
            // Unload items at current segment:
            // If already unloaded (has UNLOAD event / isCompleted), it's off the vehicle.
            // If NOT yet unloaded, check if it was loaded at an earlier segment
            final isUnloaded = ghu.isCompleted ||
                seg.operationEvents.any((ev) =>
                    ev.cnNumber?.trim().toUpperCase() == ghu.cnNumber.trim().toUpperCase() &&
                    ev.eventType.toUpperCase() == 'UNLOAD');
            if (!isUnloaded && !unloadedCnNumbers.contains(ghu.cnNumber.trim().toUpperCase())) {
              final wasLoadedEarlier = allSegments.any((s) =>
                  s.sequence < currentSeq &&
                  (s.hasDeparted ||
                      s.operationEvents.any((ev) =>
                          ev.cnNumber?.trim().toUpperCase() == ghu.cnNumber.trim().toUpperCase() &&
                          ev.eventType.toUpperCase() == 'LOAD')));
              if (wasLoadedEarlier) {
                if (!loadedGhus.any((x) => x.uniqueKey == ghu.uniqueKey)) {
                  loadedGhus.add(ghu);
                }
              }
            }
          }
        }
      }
    }

    _balanceGhuList = loadedGhus;
  }

  String _resolveToLocation() {
    final targetSeg = nextSegment ?? currentSegment;
    final name = _extractLocationName(targetSeg);
    if (name.isNotEmpty) return name;

    // Fallback: Try last route segment if available
    if (widget.controller.routeSegments.isNotEmpty) {
      final lastSeg = widget.controller.routeSegments.last;
      final lastName = _extractLocationName(lastSeg);
      if (lastName.isNotEmpty) return lastName;
    }

    return 'Destination';
  }

  String _extractLocationName(TripRouteSegmentItem seg) {
    if (seg.toLocation is Map) {
      final name = seg.toLocation['name']?.toString() ??
          seg.toLocation['nameCode']?.toString() ??
          seg.toLocation['address']?.toString();
      if (name != null && name.trim().isNotEmpty) return name.trim();
    } else if (seg.toLocation is String && seg.toLocation.toString().trim().isNotEmpty) {
      return seg.toLocation.toString().trim();
    }

    final loc = seg.location.trim();
    if (loc.isNotEmpty && loc.toLowerCase() != 'segment') {
      return loc.replaceAll(RegExp(r'^\d+\.\s*'), '');
    }

    if (seg.fromLocation is Map) {
      final name = seg.fromLocation['name']?.toString() ??
          seg.fromLocation['nameCode']?.toString() ??
          seg.fromLocation['address']?.toString();
      if (name != null && name.trim().isNotEmpty) return name.trim();
    } else if (seg.fromLocation is String && seg.fromLocation.toString().trim().isNotEmpty) {
      return seg.fromLocation.toString().trim();
    }

    return '';
  }

  String _resolveInitialKm() {
    final targetSeg = nextSegment ?? currentSegment;
    double dist = targetSeg.distance;
    if (dist <= 0 && widget.controller.routeSegments.isNotEmpty) {
      for (final seg in widget.controller.routeSegments) {
        if (seg.distance > 0) {
          dist = seg.distance;
          break;
        }
      }
      if (dist <= 0) {
        dist = widget.controller.routeSegments.first.distance;
      }
    }
    if (dist <= 0) {
      final detailRouteKm = double.tryParse(targetSeg.rawJson['routeKm']?.toString() ?? '');
      if (detailRouteKm != null && detailRouteKm > 0) {
        dist = detailRouteKm < 50 ? (detailRouteKm * 1000.0) : detailRouteKm;
      }
    }
    final rawDist = dist;
    if (rawDist > 0) {
      final km = rawDist >= 50 ? (rawDist / 1000.0) : rawDist;
      final formatted = km.toStringAsFixed(2);
      return formatted.endsWith('.00') ? km.toInt().toString() : formatted;
    }
    final rawVal = targetSeg.rawJson['distance'] ?? targetSeg.rawJson['km'];
    final parsed = double.tryParse(rawVal?.toString() ?? '');
    if (parsed != null && parsed > 0) {
      final km = parsed >= 50 ? (parsed / 1000.0) : parsed;
      final formatted = km.toStringAsFixed(2);
      return formatted.endsWith('.00') ? km.toInt().toString() : formatted;
    }
    return '0';
  }

  @override
  void dispose() {
    _toLocationController.dispose();
    _kmController.dispose();
    _dateTimeController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _transhipmentDateTime,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365)),
    );

    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_transhipmentDateTime),
    );

    if (pickedTime == null || !mounted) return;

    setState(() {
      _transhipmentDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      _dateTimeController.text = DateFormat('dd-MMM-yyyy hh:mm a').format(_transhipmentDateTime);
    });
  }

  Future<void> _openScanner() async {
    await TripGhuScannerSheet.show(
      context: context,
      segment: currentSegment,
      controller: widget.controller,
    );
    if (!mounted) return;

    // Move any scanned GHUs directly into _shiftedGhuList
    setState(() {
      final scannedItems = _balanceGhuList.where((item) =>
          widget.controller.scannedGhuNumbers.contains(item.uniqueKey) ||
          widget.controller.scannedGhuNumbers.contains(item.ghuNumber) ||
          widget.controller.scannedGhuNumbers.contains(item.displayGhuNumber)).toList();

      for (final item in scannedItems) {
        _balanceGhuList.remove(item);
        if (!_shiftedGhuList.any((s) => s.uniqueKey == item.uniqueKey)) {
          _shiftedGhuList.add(item);
        }
        _selectedBalanceKeys.remove(item.uniqueKey);
      }
    });
  }

  // ─── Shift / Transfer Actions ──────────────────────────────────────────────
  void _shiftSelected() {
    if (_selectedBalanceKeys.isEmpty) {
      SnackbarHelper.showWarning(
        'Please select at least one GHU from Balance GHUs to shift.',
        title: 'No GHUs Selected',
      );
      return;
    }
    setState(() {
      final itemsToShift = _balanceGhuList
          .where((item) => _selectedBalanceKeys.contains(item.uniqueKey))
          .toList();
      _balanceGhuList.removeWhere((item) => _selectedBalanceKeys.contains(item.uniqueKey));
      _shiftedGhuList.addAll(itemsToShift);
      _selectedBalanceKeys.clear();
    });
  }

  void _shiftAll() {
    if (_balanceGhuList.isEmpty) return;
    setState(() {
      _shiftedGhuList.addAll(_balanceGhuList);
      _balanceGhuList.clear();
      _selectedBalanceKeys.clear();
    });
  }

  void _unshiftSelected() {
    if (_selectedShiftedKeys.isEmpty) {
      SnackbarHelper.showWarning(
        'Please select at least one GHU from Shifted GHUs to return.',
        title: 'No GHUs Selected',
      );
      return;
    }
    setState(() {
      final itemsToReturn = _shiftedGhuList
          .where((item) => _selectedShiftedKeys.contains(item.uniqueKey))
          .toList();
      _shiftedGhuList.removeWhere((item) => _selectedShiftedKeys.contains(item.uniqueKey));
      _balanceGhuList.addAll(itemsToReturn);
      _selectedShiftedKeys.clear();
    });
  }

  void _unshiftAll() {
    if (_shiftedGhuList.isEmpty) return;
    setState(() {
      _balanceGhuList.addAll(_shiftedGhuList);
      _shiftedGhuList.clear();
      _selectedShiftedKeys.clear();
    });
  }

  Future<void> _submitTranshipment() async {
    // 1. Validation
    if (_fromCity == null || _fromCity!.trim().isEmpty) {
      SnackbarHelper.showWarning('Please select From (City).', title: 'Required Field');
      return;
    }

    final kmVal = double.tryParse(_kmController.text.trim());
    if (kmVal == null || kmVal < 0) {
      SnackbarHelper.showWarning('Please enter a valid KM (0 or greater).', title: 'Invalid KM');
      return;
    }

    if (_selectedVehicleId == null || _selectedVehicleId!.trim().isEmpty) {
      SnackbarHelper.showWarning('Please select a Vehicle.', title: 'Required Field');
      return;
    }

    if (_selectedDriverId == null || _selectedDriverId!.trim().isEmpty) {
      SnackbarHelper.showWarning('Please select a Driver.', title: 'Required Field');
      return;
    }

    if (_selectedReason == null || _selectedReason!.trim().isEmpty) {
      SnackbarHelper.showWarning('Please select a Reason.', title: 'Required Field');
      return;
    }

    if (_remarksController.text.trim().isEmpty) {
      SnackbarHelper.showWarning('Please enter Remarks.', title: 'Required Field');
      return;
    }

    if (_shiftedGhuList.isEmpty) {
      SnackbarHelper.showWarning(
        'Please shift at least one GHU to Shifted GHUs before submitting.',
        title: 'No GHUs Shifted',
      );
      return;
    }

    setState(() => _isSubmitting = true);

    /*
    final List<Map<String, dynamic>> remainingRouteSegments = [
      {
        "location": _fromCity!,
        "sequenceCode": "S",
        "lat": null,
        "lng": null,
      },
    ];

    // Find remaining segments from current sequence onwards
    final allSegments = widget.controller.routeSegments;
    final remainingSegs = allSegments
        .where((s) => s.sequence >= currentSegment.sequence)
        .toList();
    if (remainingSegs.isEmpty) {
      remainingSegs.add(currentSegment);
    }

    for (final seg in remainingSegs) {
      final raw = seg.rawJson;

      final originalUnloadCns = (raw['unloadCns'] is List)
          ? List<dynamic>.from(raw['unloadCns'])
          : List<dynamic>.from(seg.unloadCns);

      final List<Map<String, dynamic>> processedUnloadCns = [];
      for (var rawCn in originalUnloadCns) {
        if (rawCn is Map) {
          final cnMap = Map<String, dynamic>.from(rawCn);
          final cnNumber = cnMap['cnNumber']?.toString() ?? '';

          final shiftedForCn = _shiftedGhuList.where((g) => g.cnNumber == cnNumber).toList();
          if (shiftedForCn.isNotEmpty) {
            final shiftedSerials = shiftedForCn.map((g) => g.displayGhuNumber).toList();
            cnMap['totalPackages'] = shiftedForCn.length;
            cnMap['serials'] = shiftedSerials;
            cnMap['serialNumbers'] = shiftedSerials;
            if (cnMap['ghuDetails'] is List) {
              cnMap['ghuDetails'] = (cnMap['ghuDetails'] as List).where((gd) {
                if (gd is Map) {
                  final sNo = gd['serialNo']?.toString() ?? gd['serialNumber']?.toString() ?? '';
                  return shiftedSerials.contains(sNo);
                }
                return true;
              }).toList();
            }
          }
          processedUnloadCns.add(cnMap);
        }
      }

      final segMap = <String, dynamic>{
        "id": seg.id,
        "tripId": widget.tripId,
        "sequence": seg.sequence,
        "location": seg.location,
        "branchId": raw['branchId'],
        "lat": raw['lat'],
        "lng": raw['lng'],
        "pickupWeight": (raw['pickupWeight'] as num?)?.toDouble() ?? seg.pickupWeight,
        "deliveryWeight": (raw['deliveryWeight'] as num?)?.toDouble() ?? seg.deliveryWeight,
        "balanceWeight": (raw['balanceWeight'] as num?)?.toDouble() ?? seg.balanceWeight,
        "distance": (raw['distance'] as num?)?.toDouble() ?? seg.distance,
        "duration": (raw['duration'] as num?)?.toInt() ?? seg.duration,
        "loadCns": raw['loadCns'] ?? seg.loadCns,
        "unloadCns": processedUnloadCns.isNotEmpty ? processedUnloadCns : (raw['unloadCns'] ?? seg.unloadCns),
      };

      remainingRouteSegments.add(segMap);
    }

    final num totalDist = remainingSegs.fold<num>(
      0,
      (sum, s) => sum + (s.distance > 0 ? s.distance : 0), ); */ /*
    );
    */ final List<Map<String, dynamic>> shiftedGhus = _shiftedGhuList.map((g) {
      final ghuSl = (g.displayGhuNumber.isNotEmpty &&
              g.displayGhuNumber != '-' &&
              g.displayGhuNumber != '—')
          ? g.displayGhuNumber
          : g.ghuNumber;
      return {
        "cnNumber": g.cnNumber.trim(),
        "ghuSl": ghuSl.trim(),
        "ghuName": g.ghuName.trim(),
      };
    }).toList();

    final success = await widget.controller.submitTranshipment(
      fromCity: _fromCity!,
      toCity: _toLocationController.text.trim(),
      km: kmVal,
      vehicleId: _selectedVehicleId!,
      driverId: _selectedDriverId!,
      reason: _selectedReason!,
      transhipmentDateTime: _transhipmentDateTime,
      remarks: _remarksController.text.trim().isNotEmpty ? _remarksController.text.trim() : null,
      remainingKm: 0,
      shiftedGhus: shiftedGhus,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      Navigator.of(context).pop(true);
      widget.onSuccess?.call();
    }
  }

  Widget _buildResponsiveRow(BuildContext context, Widget child1, Widget child2) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 420) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              child1,
              const SizedBox(height: 12),
              child2,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: child1),
            const SizedBox(width: 12),
            Expanded(child: child2),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;
    final tripNum = widget.tripNumber.isNotEmpty
        ? widget.tripNumber
        : widget.controller.tripNumber.value;

    return CommonFormDialog(
      title: 'Trip Transhipment ($tripNum)',
      maxHeight: screenH * 0.94,
      maxWidth: screenW.clamp(320.0, 720.0),
      headerColor: const Color(0xFF385386),
      showCloseIcon: true,
      onClose: () => Navigator.of(context).pop(),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      showFooter: true,
      customFooter: _buildFooter(),
      children: [
        // ── Row 1: From (City) * & To Location ────────────────────────
        _buildResponsiveRow(
          context,
          LazyMockupSearchableDropdown<String>(
            label: 'From (City) *',
            hint: 'Select city',
            isRequired: true,
            value: _fromCity,
            endpoint: Endpoints.searchCity(),
            optionLabel: 'name',
            optionValue: 'name',
            labelField: 'name',
            payload: const {
              "sortBy": "name",
              "sortOrder": "asc",
              "select": {"name": true},
            },
            onChanged: (val) {
              setState(() {
                _fromCity = val;
                if (val != null && val.trim().isNotEmpty) {
                  final norm = val.trim().toLowerCase();
                  for (final seg in widget.controller.routeSegments) {
                    final segLoc = seg.location.toLowerCase();
                    final fromLocName = (seg.fromLocation is Map
                            ? seg.fromLocation['name']?.toString()
                            : seg.fromLocation?.toString())
                        ?.toLowerCase() ??
                        '';
                    if (segLoc.contains(norm) ||
                        norm.contains(segLoc) ||
                        fromLocName.contains(norm) ||
                        norm.contains(fromLocName)) {
                      if (seg.distance > 0) {
                        final km = seg.distance >= 50
                            ? (seg.distance / 1000.0)
                            : seg.distance;
                        final formatted = km.toStringAsFixed(2);
                        _kmController.text = formatted.endsWith('.00')
                            ? km.toInt().toString()
                            : formatted;
                        break;
                      }
                    }
                  }
                }
              });
            },
          ),
          CustomTextField(
            label: 'To Location',
            controller: _toLocationController,
            readOnly: true,
            hintText: '',
          ),
        ),

        const SizedBox(height: 12),

        // ── Row 2: KM * & Ownership Type ──────────────────────────────
        _buildResponsiveRow(
          context,
          CustomTextField(
            label: 'KM',
            controller: _kmController,
            keyboardType: TextInputType.number,
            isRequired: true,
            hintText: '0',
          ),
          LazyMockupSearchableDropdown<String>(
            label: 'Ownership Type',
            hint: 'All',
            value: _selectedOwnershipType,
            endpoint: Endpoints.searchGeneralCode(),
            optionLabel: 'codeValue',
            optionValue: 'codeValue',
            labelField: 'codeValue',
            payload: const {
              "sortOrder": "asc",
              "sortBy": "codeValue",
              "page": 1,
              "limit": 10,
              "filters": {"codeType": "OwnershipType"},
              "select": {"codeValue": true, "id": true},
            },
            onChanged: (val) {
              setState(() => _selectedOwnershipType = val);
            },
          ),
        ),

        const SizedBox(height: 12),

        // ── Row 3: Vehicle * & Driver * ────────────────────────────────
        _buildResponsiveRow(
          context,
          LazyMockupSearchableDropdown<String>(
            label: 'Vehicle *',
            hint: 'Select a vehicle',
            isRequired: true,
            value: _selectedVehicleId,
            endpoint: Endpoints.searchVehicle(),
            optionLabel: 'vehicleNumber',
            optionValue: 'id',
            labelField: 'vehicleNumber',
            payload: const {
              "sortOrder": "asc",
              "sortBy": "vehicleNumber",
              "filters": {
                "vehicleStatus": {
                  "codeValue": {
                    "in": ["DNA", "Available"]
                  }
                }
              },
              "select": {
                "id": 1,
                "vehicleNumber": 1,
                "driverId": 1,
                "driverName": 1,
                "ownershipType": 1,
              },
              "page": 1,
              "limit": 10,
            },
            selectedOptionData: _selectedVehicleId != null && _selectedVehicleNumber != null
                ? {
                    "id": _selectedVehicleId,
                    "vehicleNumber": _selectedVehicleNumber,
                  }
                : null,
            onChanged: (val) {
              setState(() => _selectedVehicleId = val);
            },
            onOptionSelected: (opt) {
              if (opt != null) {
                setState(() {
                  _selectedVehicleId = opt['id']?.toString();
                  _selectedVehicleNumber = opt['vehicleNumber']?.toString();
                  final dId = opt['driverId']?.toString();
                  final dName = opt['driverName']?.toString();
                  if (dId != null && dId.isNotEmpty) {
                    _selectedDriverId = dId;
                    _selectedDriverName = dName ?? '';
                  }
                  final ownType = opt['ownershipType']?.toString();
                  if (ownType != null &&
                      ownType.isNotEmpty &&
                      (_selectedOwnershipType == null || _selectedOwnershipType == 'All')) {
                    _selectedOwnershipType = ownType;
                  }
                });
              }
            },
          ),
          LazyMockupSearchableDropdown<String>(
            label: 'Driver *',
            hint: 'Select a driver',
            isRequired: true,
            value: _selectedDriverId,
            endpoint: Endpoints.searchDriver(),
            optionLabel: 'name',
            optionValue: 'id',
            labelField: 'name',
            payload: const {
              "sortOrder": "asc",
              "sortBy": "name",
              "filters": {},
              "select": {"name": true, "id": true},
              "page": 1,
              "limit": 10,
            },
            selectedOptionData: _selectedDriverId != null && _selectedDriverName != null
                ? {
                    "id": _selectedDriverId,
                    "name": _selectedDriverName,
                  }
                : null,
            onChanged: (val) {
              setState(() => _selectedDriverId = val);
            },
            onOptionSelected: (opt) {
              if (opt != null) {
                setState(() {
                  _selectedDriverId = opt['id']?.toString();
                  _selectedDriverName = opt['name']?.toString();
                });
              }
            },
          ),
        ),

        const SizedBox(height: 12),

        // ── Row 4: Reason * & Transhipment Date & Time * ───────────────
        _buildResponsiveRow(
          context,
          LazyMockupSearchableDropdown<String>(
            label: 'Reason *',
            hint: 'Select Reason',
            isRequired: true,
            value: _selectedReason,
            endpoint: Endpoints.searchGeneralCode(),
            optionLabel: 'codeValue',
            optionValue: 'codeValue',
            labelField: 'codeValue',
            payload: const {
              "sortOrder": "asc",
              "sortBy": "codeValue",
              "filters": {"codeType": "transhipmentReason"},
              "select": {"codeValue": true},
              "page": 1,
              "limit": 10,
            },
            onChanged: (val) {
              setState(() => _selectedReason = val);
            },
          ),
          CustomTextField(
            label: 'Transhipment Date & Time',
            controller: _dateTimeController,
            readOnly: true,
            isRequired: true,
            hintText: 'Select Date & Time',
            suffixIcon: const Icon(
              Icons.calendar_month_outlined,
              size: 18,
              color: Color(0xFF64748B),
            ),
            onTap: _pickDateTime,
          ),
        ),

        const SizedBox(height: 12),

        // ── Row 5: Remarks ─────────────────────────────────────────────
        CustomTextField(
          label: 'Remarks',
          isRequired: true,
          hintText: 'Enter Remarks',
          controller: _remarksController,
          maxLines: 2,
        ),

        const SizedBox(height: 16),

        // ── Balance GHUs Section ───────────────────────────────────────
        _buildBalanceGhusHeader(),
        const SizedBox(height: 8),
        _buildGhuCards(
          items: _balanceGhuList,
          selectedKeys: _selectedBalanceKeys,
          onSelectAll: (val) {
            setState(() {
              if (val == true) {
                _selectedBalanceKeys.addAll(_balanceGhuList.map((e) => e.uniqueKey));
              } else {
                _selectedBalanceKeys.clear();
              }
            });
          },
          onToggleItem: (uniqueKey) {
            setState(() {
              if (_selectedBalanceKeys.contains(uniqueKey)) {
                _selectedBalanceKeys.remove(uniqueKey);
              } else {
                _selectedBalanceKeys.add(uniqueKey);
              }
            });
          },
          emptyText: 'No data found',
        ),

        // ── Transfer Action Buttons ────────────────────────────────────
        _buildTransferButtonsRow(),

        // ── Shifted GHUs Section ───────────────────────────────────────
        _buildShiftedGhusHeader(),
        const SizedBox(height: 8),
        _buildGhuCards(
          items: _shiftedGhuList,
          selectedKeys: _selectedShiftedKeys,
          onSelectAll: (val) {
            setState(() {
              if (val == true) {
                _selectedShiftedKeys.addAll(_shiftedGhuList.map((e) => e.uniqueKey));
              } else {
                _selectedShiftedKeys.clear();
              }
            });
          },
          onToggleItem: (uniqueKey) {
            setState(() {
              if (_selectedShiftedKeys.contains(uniqueKey)) {
                _selectedShiftedKeys.remove(uniqueKey);
              } else {
                _selectedShiftedKeys.add(uniqueKey);
              }
            });
          },
          emptyText: 'No data found',
        ),
      ],
    );
  }

  Widget _buildBalanceGhusHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Text(
              'Balance GHUs',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${_balanceGhuList.length}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2563EB),
                ),
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: _openScanner,
          icon: const Icon(Icons.qr_code_scanner_rounded, size: 14, color: Colors.white),
          label: const Text(
            'Start Scanning',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
        ),
      ],
    );
  }

  Widget _buildShiftedGhusHeader() {
    return Row(
      children: [
        const Text(
          'Shifted GHUs',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '${_shiftedGhuList.length}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFFB45309),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransferButtonsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Shift selected ->
          _buildTransferButton(
            icon: Icons.arrow_forward_rounded,
            onTap: _shiftSelected,
            tooltip: 'Shift Selected',
          ),
          const SizedBox(width: 10),
          // Shift all >>
          _buildTransferButton(
            icon: Icons.keyboard_double_arrow_right_rounded,
            onTap: _shiftAll,
            tooltip: 'Shift All',
          ),
          const SizedBox(width: 10),
          // Unshift selected <-
          _buildTransferButton(
            icon: Icons.arrow_back_rounded,
            onTap: _unshiftSelected,
            tooltip: 'Return Selected',
          ),
          const SizedBox(width: 10),
          // Unshift all <<
          _buildTransferButton(
            icon: Icons.keyboard_double_arrow_left_rounded,
            onTap: _unshiftAll,
            tooltip: 'Return All',
          ),
        ],
      ),
    );
  }

  Widget _buildTransferButton({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF59E0B),
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 18,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildGhuCards({
    required List<TripGhuExecutionItem> items,
    required Set<String> selectedKeys,
    required ValueChanged<bool?> onSelectAll,
    required ValueChanged<String> onToggleItem,
    required String emptyText,
  }) {
    final isAllSelected = items.isNotEmpty && selectedKeys.length == items.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Select All Bar
        if (items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 2, right: 2),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: Checkbox(
                    value: isAllSelected,
                    onChanged: onSelectAll,
                    activeColor: const Color(0xFF2563EB),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Select All (${items.length})',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
                if (selectedKeys.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Text(
                    '• ${selectedKeys.length} selected',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ],
              ],
            ),
          ),

        // Cards List or Empty State
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            alignment: Alignment.center,
            child: Text(
              emptyText,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF64748B),
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = selectedKeys.contains(item.uniqueKey);

                return CommonItemCard(
                  showIndex: true,
                  indexWidget: SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: isSelected,
                      onChanged: (_) => onToggleItem(item.uniqueKey),
                      activeColor: const Color(0xFF2563EB),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  title: 'GHU #${item.displayGhuNumber.isNotEmpty ? item.displayGhuNumber : '—'}',
                  titleColor: const Color(0xFF1E293B),
                  headerPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  bodyPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  margin: const EdgeInsets.only(bottom: 6),
                  borderRadius: 8.0,
                  backgroundColor: isSelected ? const Color(0xFFF0F7FF) : Colors.white,
                  border: Border.all(
                    color: isSelected ? const Color(0xFF93C5FD) : const Color(0xFFE2E8F0),
                    width: isSelected ? 1.5 : 1.0,
                  ),
                  tag: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Text(
                      item.cnNumber,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1D4ED8),
                      ),
                    ),
                  ),
                  onTap: () => onToggleItem(item.uniqueKey),
                  child: Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined, size: 13, color: Color(0xFF64748B)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.ghuName,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF475569),
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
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
          // Cancel Button (Red)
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

          // Submit Button (Blue)
          ElevatedButton.icon(
            onPressed: _isSubmitting ? null : _submitTranshipment,
            icon: _isSubmitting
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.check_rounded, size: 14, color: Colors.white),
            label: Text(
              _isSubmitting ? 'Submitting...' : 'Submit',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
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
