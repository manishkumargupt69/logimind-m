import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/features/operations/planning/tripPlanning/models/tripPlanningModels.dart';
import '../../controllers/trip_execution_detail_controller.dart';
import '../../models/trip_execution_detail_model.dart';
import 'trip_execution_history_dialog.dart';

/// Unified Trip Event dialog used across both Trip Execution list (card/chips)
/// and Trip Execution detail screens.
class TripEventDialog extends StatefulWidget {
  final TripPlanningRecord? trip;
  final TripExecutionDetailController? controller;
  final String? tripId;
  final String? tripNumber;
  final VoidCallback? onEventAdded;

  const TripEventDialog({
    super.key,
    this.trip,
    this.controller,
    this.tripId,
    this.tripNumber,
    this.onEventAdded,
  });

  @override
  State<TripEventDialog> createState() => _TripEventDialogState();
}

class _TripEventDialogState extends State<TripEventDialog> {
  final TextEditingController _dateTimeController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();

  String? _selectedEventId;
  String? _selectedSubEventId;
  DateTime _selectedDateTime = DateTime.now();
  bool _isSubmitting = false;

  List<dynamic> _refreshedTripEvents = [];
  Map<String, dynamic>? _refreshedTripData;

  @override
  void initState() {
    super.initState();
    _dateTimeController.text = DateFormat('dd-MMM-yyyy hh:mm a').format(_selectedDateTime);
    _refreshTripEventsIfStandalone();
  }

  @override
  void dispose() {
    _dateTimeController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  String get _effectiveTripId {
    if (widget.tripId != null && widget.tripId!.isNotEmpty) return widget.tripId!;
    if (widget.controller != null && widget.controller!.tripId.isNotEmpty) {
      return widget.controller!.tripId;
    }
    if (widget.trip != null) return widget.trip!.id;
    return '';
  }

  String get _effectiveTripNumber {
    if (widget.tripNumber != null && widget.tripNumber!.isNotEmpty) return widget.tripNumber!;
    if (widget.controller != null && widget.controller!.tripNumber.value.isNotEmpty) {
      return widget.controller!.tripNumber.value;
    }
    if (widget.trip != null) return widget.trip!.tripNumber;
    return '';
  }

  List<TripRouteSegmentItem> get _effectiveRouteSegments {
    if (widget.controller != null) {
      return widget.controller!.routeSegments;
    }
    return const [];
  }

  List<dynamic> get _effectiveTripEvents {
    if (_refreshedTripEvents.isNotEmpty) {
      return _refreshedTripEvents;
    }
    if (widget.controller != null && widget.controller!.tripDetail.value != null) {
      return widget.controller!.tripDetail.value!.tripEvents;
    }
    if (widget.trip != null) {
      return List<dynamic>.from(widget.trip!.tripEvents);
    }
    return const [];
  }

  dynamic get _latestTripEvent {
    final events = _effectiveTripEvents;
    if (events.isEmpty) return null;
    dynamic latest;
    DateTime? latestDate;
    for (final ev in events) {
      final dateStr = (ev is Map
              ? (ev['eventDate'] ?? ev['createdAt'])
              : (ev is TripEvent ? (ev.eventDate ?? ev.raw?['createdAt']) : null))
          ?.toString();
      final dt = dateStr != null ? DateTime.tryParse(dateStr) : null;
      if (latest == null) {
        latest = ev;
        latestDate = dt;
      } else if (dt != null && (latestDate == null || dt.isAfter(latestDate))) {
        latest = ev;
        latestDate = dt;
      }
    }
    return latest;
  }


  String get _lastEventText {
    if (widget.controller != null && widget.controller!.lastEventName != 'None') {
      return widget.controller!.lastEventName;
    }
    if (_refreshedTripData != null) {
      final sub = _refreshedTripData!['lastEventSubEvent']?.toString();
      if (sub != null && sub.trim().isNotEmpty) return sub.trim();
      final details = _refreshedTripData!['lastEventDetails'];
      if (details is Map && details['name'] != null && details['name'].toString().trim().isNotEmpty) {
        return details['name'].toString().trim();
      }
      final evName = _refreshedTripData!['lastEventName'] ?? _refreshedTripData!['lastEvent'];
      if (evName != null && evName.toString().trim().isNotEmpty) {
        return evName.toString().trim();
      }
    }
    final latest = _latestTripEvent;
    if (latest != null) {
      final name = _extractEventName(latest);
      if (name != null && name.isNotEmpty) return name;
    }
    return 'None';
  }

  String? _extractEventName(dynamic rawEvent) {
    if (rawEvent is Map) {
      final evName = rawEvent['eventName'];
      if (evName is Map && evName['codeValue'] != null) {
        return evName['codeValue'].toString().trim();
      }
      if (evName is String && evName.trim().isNotEmpty) {
        return evName.trim();
      }
      final ev = rawEvent['event'];
      if (ev is Map && ev['nameCode'] != null) {
        return ev['nameCode'].toString().trim();
      }
      if (rawEvent['eventCode'] != null) {
        return rawEvent['eventCode'].toString().trim();
      }
      if (rawEvent['nameCode'] != null) {
        return rawEvent['nameCode'].toString().trim();
      }
    } else if (rawEvent is TripEvent) {
      return rawEvent.eventName ?? rawEvent.raw?['eventCode']?.toString();
    }
    return null;
  }

  Future<void> _refreshTripEventsIfStandalone() async {
    if (widget.controller != null || _effectiveTripId.isEmpty) return;
    try {
      final apiService = Get.find<ApiService>();
      var res = await apiService.postJson(
        Endpoints.detailsTrip(_effectiveTripId),
        {
          "filters": {"id": _effectiveTripId},
          "select": {
            "id": true,
            "lastEventName": true,
            "lastEvent": true,
            "lastEventDetails": true,
            "lastEventSubEvent": true,
            "tripEvents": true,
          }
        },
      );
      if (res == null || res['data'] == null) {
        res = await apiService.getJson(Endpoints.detailsEmptyTrip(_effectiveTripId));
      }
      final tripData = (res?['data'] is Map && res!['data']['data'] != null)
          ? res['data']['data']
          : res?['data'];
      if (tripData is Map && mounted) {
        setState(() {
          _refreshedTripData = Map<String, dynamic>.from(tripData);
          if (tripData['tripEvents'] is List) {
            _refreshedTripEvents = List<dynamic>.from(tripData['tripEvents']);
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
      );

      if (pickedTime != null && mounted) {
        setState(() {
          _selectedDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
          _dateTimeController.text =
              DateFormat('dd-MMM-yyyy hh:mm a').format(_selectedDateTime);
        });
      }
    }
  }

  Future<void> _handleSubmit() async {
    if (_selectedEventId == null || _selectedEventId!.isEmpty) {
      SnackbarHelper.showWarning(
        'Please select an Event Name before submitting.',
        title: 'Validation Error',
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      if (widget.controller != null) {
        final success = await widget.controller!.addTripEvent(
          eventId: _selectedEventId!,
          subEventId: _selectedSubEventId,
          eventDate: _selectedDateTime,
          remark: _remarkController.text.trim(),
        );

        if (mounted) {
          setState(() => _isSubmitting = false);
          if (success) {
            Navigator.of(context).pop();
            widget.onEventAdded?.call();
          }
        }
      } else {
        final payload = <String, dynamic>{
          'tripId': _effectiveTripId,
          'eventId': _selectedEventId,
          if (_selectedSubEventId != null && _selectedSubEventId!.isNotEmpty)
            'subEventId': _selectedSubEventId,
          'eventDate': _selectedDateTime.toUtc().toIso8601String(),
          'remark': _remarkController.text.trim(),
        };

        final apiService = Get.find<ApiService>();
        final response = await apiService.postJson(Endpoints.addTripEvent(), payload);

        if (mounted) {
          setState(() => _isSubmitting = false);
        }

        if (response != null &&
            (response['status'] == 'success' || response['success'] == true)) {
          if (mounted) {
            Navigator.of(context).pop();
          }
          SnackbarHelper.showSuccess(
            response['message']?.toString() ?? 'Trip event added successfully.',
            title: 'Success',
          );
          widget.onEventAdded?.call();
        } else {
          final errorMsg =
              response?['message']?.toString() ?? 'Failed to add trip event.';
          SnackbarHelper.showError(errorMsg, title: 'Error');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
      SnackbarHelper.showError('Error adding trip event: $e', title: 'Error');
    }
  }

  void _openEventHistory() {
    Get.dialog(
      TripExecutionHistoryDialog(
        routeSegments: _effectiveRouteSegments,
        tripEvents: _effectiveTripEvents,
      ),
      barrierDismissible: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;
    final tripNum = _effectiveTripNumber;
    final title = tripNum.isNotEmpty ? 'Trip Event ($tripNum)' : 'Trip Event';
    final lastEventText = _lastEventText;

    final eventPayload = const <String, dynamic>{
      'sortOrder': 'asc',
      'sortBy': 'nameCode',
      'include': {
        'eventName': {'select': {'codeValue': true}},
        'subEvents': {'select': {'nameCode': true, 'id': true}}
      },
      'filters': {},
      'page': 1,
      'limit': 20,
    };

    final subEventPayload = <String, dynamic>{
      'sortOrder': 'asc',
      'sortBy': 'nameCode',
      'filters': {'eventId': _selectedEventId ?? ''},
      'select': {'nameCode': true, 'id': true},
      'page': 1,
      'limit': 10,
    };

    return CommonFormDialog(
      title: title,
      maxHeight: screenH * 0.90,
      maxWidth: screenW.clamp(320.0, 520.0),
      headerColor: const Color(0xFF385386),
      showCloseIcon: true,
      onClose: () => Navigator.of(context).pop(),
      headerTrailing: InkWell(
        onTap: _openEventHistory,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFF59E0B),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.history_rounded, size: 14, color: Colors.white),
              SizedBox(width: 4),
              Text(
                'View History',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
      topContent: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: const BoxDecoration(
          color: Color(0xFFEFF6FF),
          border: Border(
            bottom: BorderSide(color: Color(0xFFDBEAFE)),
          ),
        ),
        child: Row(
          children: [
            const Text(
              'LAST EVENT: ',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2563EB),
              ),
            ),
            Expanded(
              child: Text(
                lastEventText,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      showFooter: true,
      customFooter: _buildFooter(context),
      children: [
        // Event Name Dropdown
        LazyMockupSearchableDropdown<String>(
          label: 'Event Name',
          hint: 'Select Event Name',
          value: _selectedEventId,
          endpoint: Endpoints.searchEvent(),
          optionLabel: 'nameCode',
          optionValue: 'id',
          labelField: 'nameCode',
          isRequired: true,
          autoSort: false,
          payload: eventPayload,
          onChanged: (val) {
            setState(() {
              _selectedEventId = val;
              _selectedSubEventId = null;
            });
          },
        ),

        const SizedBox(height: 16),

        // Sub Event Dropdown (Enabled only when Event Name is selected)
        LazyMockupSearchableDropdown<String>(
          key: ValueKey('sub_event_${_selectedEventId ?? "empty"}'),
          label: 'Sub Event',
          hint: 'Select Sub Event',
          value: _selectedSubEventId,
          enabled: _selectedEventId != null && _selectedEventId!.isNotEmpty,
          endpoint: Endpoints.searchSubEvent(),
          optionLabel: 'nameCode',
          optionValue: 'id',
          labelField: 'nameCode',
          isRequired: false,
          autoSort: false,
          payload: subEventPayload,
          onChanged: (val) {
            setState(() {
              _selectedSubEventId = val;
            });
          },
        ),

        const SizedBox(height: 16),

        // Event Date Picker
        CustomTextField(
          controller: _dateTimeController,
          label: 'Event Date',
          hintText: 'Select Event Date',
          isRequired: true,
          readOnly: true,
          onTap: _pickDateTime,
          suffixIcon: IconButton(
            icon: const Icon(
              Icons.calendar_month_outlined,
              size: 20,
              color: Color(0xFF64748B),
            ),
            onPressed: _pickDateTime,
          ),
        ),

        const SizedBox(height: 16),

        // Remarks Input
        CustomTextField(
          controller: _remarkController,
          label: 'Remarks',
          hintText: 'Enter Remarks',
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    final canSubmit = !_isSubmitting && _selectedEventId != null && _selectedEventId!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Cancel Button
          ElevatedButton.icon(
            onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, size: 16, color: Colors.white),
            label: const Text(
              'Cancel',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
          const SizedBox(width: 12),

          // Submit Button
          ElevatedButton(
            onPressed: canSubmit ? _handleSubmit : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              disabledBackgroundColor: const Color(0xFFFDE68A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 16, color: Colors.white),
                      SizedBox(width: 6),
                      Text(
                        'Submit',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
