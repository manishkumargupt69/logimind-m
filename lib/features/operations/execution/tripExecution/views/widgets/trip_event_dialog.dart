import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/core/widgets/dropdowns/searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/features/operations/planning/tripPlanning/models/tripPlanningModels.dart';

class TripEventDialog extends StatefulWidget {
  final TripPlanningRecord trip;
  final VoidCallback? onEventAdded;

  const TripEventDialog({
    super.key,
    required this.trip,
    this.onEventAdded,
  });

  @override
  State<TripEventDialog> createState() => _TripEventDialogState();
}

class _TripEventDialogState extends State<TripEventDialog> {
  final _remarkController = TextEditingController();
  final _dateTimeController = TextEditingController();

  List<TripEvent> _tripEvents = [];
  List<dynamic> _eventList = [];
  List<dynamic> _allEventsList = [];
  List<SearchableDropdownItem<String>> _eventItems = [];
  bool _isLoadingEvents = false;

  List<SearchableDropdownItem<String>> _subEventItems = [];
  bool _isLoadingSubEvents = false;

  String? _selectedEventId;
  String? _selectedSubEventId;
  DateTime _selectedDateTime = DateTime.now();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _tripEvents = List<TripEvent>.from(widget.trip.tripEvents);
    _dateTimeController.text = DateFormat('dd-MMM-yyyy hh:mm a').format(_selectedDateTime);
    _loadEvents();
    _refreshTripDetails();
  }

  @override
  void dispose() {
    _remarkController.dispose();
    _dateTimeController.dispose();
    super.dispose();
  }

  List<TripEvent> get _effectiveTripEvents =>
      _tripEvents.isNotEmpty ? _tripEvents : widget.trip.tripEvents;

  TripEvent? get _latestTripEvent {
    final events = _effectiveTripEvents;
    if (events.isEmpty) return null;
    return events.reduce((prev, curr) {
      if (prev.eventDate == null) return curr;
      if (curr.eventDate == null) return prev;
      final prevDate = DateTime.tryParse(prev.eventDate!) ?? DateTime(1970);
      final currDate = DateTime.tryParse(curr.eventDate!) ?? DateTime(1970);
      return currDate.isAfter(prevDate) ? curr : prev;
    });
  }

  String? _safeExtractEventName(dynamic rawEvent, String? fallback) {
    if (rawEvent is Map) {
      final evName = rawEvent['eventName'];
      if (evName is Map && evName['codeValue'] != null) {
        final str = evName['codeValue'].toString().trim();
        if (str.isNotEmpty) return str;
      }
      if (evName is String && evName.trim().isNotEmpty) {
        return evName.trim();
      }
      final ev = rawEvent['event'];
      if (ev is Map) {
        final innerName = ev['eventName'];
        if (innerName is Map && innerName['codeValue'] != null) {
          final str = innerName['codeValue'].toString().trim();
          if (str.isNotEmpty) return str;
        }
        if (innerName is String && innerName.trim().isNotEmpty) {
          return innerName.trim();
        }
        if (ev['nameCode'] != null) {
          final str = ev['nameCode'].toString().trim();
          if (str.isNotEmpty) return str;
        }
      } else if (ev is String && ev.trim().isNotEmpty) {
        return ev.trim();
      }
      if (rawEvent['nameCode'] != null) {
        final str = rawEvent['nameCode'].toString().trim();
        if (str.isNotEmpty) return str;
      }
    }
    if (fallback != null && fallback.trim().isNotEmpty) {
      return fallback.trim();
    }
    return null;
  }

  String? _safeExtractSubEventName(dynamic rawEvent) {
    if (rawEvent is Map) {
      // 1. Direct subEvent object
      final sub = rawEvent['subEvent'];
      if (sub is Map) {
        final val = sub['nameCode'] ?? sub['codeValue'] ?? sub['name'] ?? sub['subEventName'];
        if (val != null && val.toString().trim().isNotEmpty && val.toString().trim() != '-') {
          return val.toString().trim();
        }
      } else if (sub is String && sub.trim().isNotEmpty && sub.trim() != '-') {
        return sub.trim();
      }

      // 2. Direct subEventName string
      final subName = rawEvent['subEventName'];
      if (subName != null && subName.toString().trim().isNotEmpty && subName.toString().trim() != '-') {
        return subName.toString().trim();
      }

      // 3. Direct subEvents list on rawEvent
      final subEvents = rawEvent['subEvents'];
      if (subEvents is List && subEvents.isNotEmpty) {
        final names = subEvents.map((s) {
          if (s is Map) {
            return s['nameCode'] ?? s['codeValue'] ?? s['name'] ?? '';
          }
          return s.toString();
        }).where((s) => s.toString().trim().isNotEmpty).join(', ');
        if (names.isNotEmpty) return names;
      }

      // 4. Direct event.subEvents on rawEvent['event']
      final ev = rawEvent['event'];
      if (ev is Map) {
        final evSub = ev['subEvent'];
        if (evSub is Map) {
          final val = evSub['nameCode'] ?? evSub['codeValue'] ?? evSub['name'];
          if (val != null && val.toString().trim().isNotEmpty && val.toString().trim() != '-') {
            return val.toString().trim();
          }
        }
        final evSubEvents = ev['subEvents'];
        if (evSubEvents is List && evSubEvents.isNotEmpty) {
          final names = evSubEvents.map((s) {
            if (s is Map) {
              return s['nameCode'] ?? s['codeValue'] ?? s['name'] ?? '';
            }
            return s.toString();
          }).where((s) => s.toString().trim().isNotEmpty).join(', ');
          if (names.isNotEmpty) return names;
        }
      }

      // 5. Look up by subEventId across _eventList and _allEventsList
      final subEventId = rawEvent['subEventId']?.toString();
      final eventId = rawEvent['eventId']?.toString();
      final eventCode = rawEvent['eventCode']?.toString();

      final combinedList = <dynamic>[..._eventList, ..._allEventsList];

      if (subEventId != null && subEventId.isNotEmpty) {
        for (final e in combinedList) {
          if (e is Map) {
            final subs = e['subEvents'];
            if (subs is List) {
              for (final s in subs) {
                if (s is Map && s['id']?.toString() == subEventId) {
                  final name = s['nameCode'] ?? s['codeValue'] ?? s['name'];
                  if (name != null && name.toString().trim().isNotEmpty) {
                    return name.toString().trim();
                  }
                }
              }
            }
          }
        }
      }

      // 6. Look up by eventId or eventCode across combinedList
      for (final e in combinedList) {
        if (e is Map) {
          final isMatch = (eventId != null && e['id']?.toString() == eventId) ||
              (eventCode != null && e['eventCode']?.toString() == eventCode);
          if (isMatch) {
            final subs = e['subEvents'];
            if (subs is List && subs.isNotEmpty) {
              final names = subs.map((s) {
                if (s is Map) {
                  return s['nameCode'] ?? s['codeValue'] ?? s['name'] ?? '';
                }
                return s.toString();
              }).where((s) => s.toString().trim().isNotEmpty).join(', ');
              if (names.isNotEmpty) return names;
            }
            break;
          }
        }
      }
    }
    return null;
  }

  String? _safeExtractEventCode(dynamic raw) {
    if (raw is Map) {
      final code = raw['eventCode'] ?? raw['eventType'] ?? raw['code'];
      if (code != null && code.toString().trim().isNotEmpty && code.toString().trim() != '-') {
        return code.toString().trim();
      }
      final ev = raw['event'];
      if (ev is Map) {
        final innerCode = ev['eventCode'] ?? ev['code'];
        if (innerCode != null && innerCode.toString().trim().isNotEmpty) {
          return innerCode.toString().trim();
        }
      }
    }
    return null;
  }

  String? _safeExtractRemark(dynamic raw) {
    if (raw is Map) {
      final r = raw['remark'] ?? raw['remarks'] ?? raw['description'];
      if (r != null && r.toString().trim().isNotEmpty && r.toString().trim() != '-') {
        return r.toString().trim();
      }
    }
    return null;
  }

  String? _safeExtractCreatedBy(dynamic raw) {
    if (raw is Map) {
      final cb = raw['createdBy'] ?? raw['createdByName'] ?? raw['createdByUser'];
      if (cb is Map) {
        final name = cb['name'] ?? cb['userName'] ?? cb['employeeName'];
        if (name != null && name.toString().trim().isNotEmpty) return name.toString().trim();
      } else if (cb != null && cb.toString().trim().isNotEmpty && cb.toString().trim() != '-') {
        return cb.toString().trim();
      }
    }
    return null;
  }

  String? _safeExtractCreatedAt(dynamic raw) {
    if (raw is Map) {
      final ca = raw['createdAt'];
      if (ca != null && ca.toString().trim().isNotEmpty) {
        try {
          final parsed = DateTime.parse(ca.toString());
          return DateFormat('dd-MMM-yyyy hh:mm a').format(parsed);
        } catch (_) {
          return ca.toString();
        }
      }
    }
    return null;
  }

  String get _lastEventText {
    final latest = _latestTripEvent;
    if (latest == null) {
      return 'LAST EVENT: None';
    }
    var eventName = _safeExtractEventName(latest.raw, latest.eventName);
    if ((eventName == null || eventName.isEmpty) && latest.eventId != null) {
      for (final e in _eventList) {
        if (e is Map && e['id']?.toString() == latest.eventId) {
          final evName = e['eventName'];
          if (evName is Map && evName['codeValue'] != null) {
            eventName = evName['codeValue'].toString().trim();
          } else if (evName is String && evName.trim().isNotEmpty) {
            eventName = evName.trim();
          } else {
            eventName = e['nameCode']?.toString().trim();
          }
          break;
        }
      }
    }

    final subEventName = _safeExtractSubEventName(latest.raw);
    if (eventName != null && eventName.isNotEmpty) {
      if (subEventName != null && subEventName.isNotEmpty) {
        return 'LAST EVENT: $eventName - $subEventName';
      }
      return 'LAST EVENT: $eventName';
    }
    return 'LAST EVENT: —';
  }

  String? get _lastEventId {
    final latest = _latestTripEvent;
    if (latest == null) return null;
    if (latest.eventId != null && latest.eventId!.isNotEmpty) {
      return latest.eventId;
    }
    if (latest.raw is Map) {
      final id = latest.raw!['eventId'] ?? latest.raw!['id'];
      if (id != null && id.toString().isNotEmpty) {
        return id.toString();
      }
    }
    return null;
  }

  Map<String, dynamic> _buildEventFilter() {
    final lastId = _lastEventId;
    if (lastId != null && lastId.isNotEmpty) {
      return {
        'OR': [
          {
            'prerequisite': {
              'some': {'prerequisiteId': lastId}
            }
          },
          {'id': lastId}
        ]
      };
    }
    return {
      'prerequisite': {'none': {}}
    };
  }

  Future<void> _refreshTripDetails() async {
    try {
      final apiService = Get.find<ApiService>();
      final payload = {
        "filters": {"id": widget.trip.id},
        "select": {
          "id": true,
          "tripNumber": true,
          "tripEvents": true,
          "vehicle": true,
          "driver": true,
          "routeSegment": {
            "include": {
              "operationEvents": {
                "include": {"podDocuments": true}
              }
            }
          }
        }
      };
      var res = await apiService.postJson(Endpoints.detailsTrip(widget.trip.id), payload);
      if (res == null || res['data'] == null) {
        res = await apiService.getJson(Endpoints.detailsEmptyTrip(widget.trip.id));
      }
      final tripData = (res?['data'] is Map && res!['data']['data'] != null)
          ? res['data']['data']
          : res?['data'];
      if (tripData != null && tripData['tripEvents'] is List) {
        final freshEvents = (tripData['tripEvents'] as List)
            .whereType<Map>()
            .map((e) => TripEvent.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (mounted && freshEvents.isNotEmpty) {
          setState(() {
            _tripEvents = freshEvents;
          });
          _loadEvents();
        }
      }
    } catch (e) {
      debugPrint('Error refreshing trip details: $e');
    }
  }

  Future<void> _loadEvents() async {
    setState(() => _isLoadingEvents = true);
    try {
      final apiService = Get.find<ApiService>();
      final filters = _buildEventFilter();

      final payload = <String, dynamic>{
        'sortOrder': 'asc',
        'sortBy': 'nameCode',
        'include': {
          'prerequisite': {
            'include': {
              'event': {
                'select': {'nameCode': true}
              }
            }
          },
          'eventName': {'select': {'codeValue': true}},
          'subEvents': {'select': {'nameCode': true, 'id': true}}
        },
        'filters': filters,
        'page': 1,
        'limit': 10,
      };

      final response = await apiService.postJson(Endpoints.searchEvent(), payload);
      final rawList = response?['data']?['data'] as List? ?? [];

      if (mounted) {
        setState(() {
          _eventList = rawList;
          _eventItems = rawList.whereType<Map>().map<SearchableDropdownItem<String>>((e) {
            String? displayLabel;
            final evName = e['eventName'];
            if (evName is Map && evName['codeValue'] != null) {
              displayLabel = evName['codeValue'].toString().trim();
            } else if (evName is String && evName.trim().isNotEmpty) {
              displayLabel = evName.trim();
            }
            if (displayLabel == null || displayLabel.isEmpty) {
              displayLabel = e['nameCode']?.toString().trim();
            }
            return SearchableDropdownItem(
              value: e['id']?.toString() ?? '',
              label: (displayLabel != null && displayLabel.isNotEmpty) ? displayLabel : 'Unnamed Event',
            );
          }).toList();
        });

        // Also fetch general events in background to ensure all subEvents can be resolved in history cards
        final allEventsPayload = <String, dynamic>{
          'sortOrder': 'asc',
          'sortBy': 'nameCode',
          'include': {
            'eventName': {'select': {'codeValue': true}},
            'subEvents': {'select': {'nameCode': true, 'id': true}}
          },
          'page': 1,
          'limit': 50,
        };
        apiService.postJson(Endpoints.searchEvent(), allEventsPayload).then((res) {
          final list = res?['data']?['data'] as List? ?? [];
          if (mounted && list.isNotEmpty) {
            setState(() {
              _allEventsList = list;
            });
          }
        }).catchError((_) {});
      }
    } catch (e) {
      debugPrint('Error loading events: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingEvents = false);
      }
    }
  }

  Future<void> _onEventSelected(String? eventId) async {
    setState(() {
      _selectedEventId = eventId;
      _selectedSubEventId = null;
      _subEventItems = [];
    });

    if (eventId == null || eventId.isEmpty) return;

    Map? selectedEvent;
    for (final e in _eventList) {
      if (e is Map && e['id']?.toString() == eventId) {
        selectedEvent = e;
        break;
      }
    }

    setState(() => _isLoadingSubEvents = true);
    try {
      final apiService = Get.find<ApiService>();
      final payload = <String, dynamic>{
        'sortOrder': 'asc',
        'sortBy': 'nameCode',
        'filters': {'eventId': eventId},
        'select': {'nameCode': true, 'id': true},
        'page': 1,
        'limit': 10,
      };

      var response = await apiService.postJson(Endpoints.searchSubEvent(), payload);
      var raw = response?['data']?['data'] as List? ?? [];

      // Fallback 1: If empty, try with eventNameId if available
      if (raw.isEmpty && selectedEvent != null && selectedEvent['eventNameId'] != null) {
        final altPayload = Map<String, dynamic>.from(payload);
        altPayload['filters'] = {'eventId': selectedEvent['eventNameId'].toString()};
        response = await apiService.postJson(Endpoints.searchSubEvent(), altPayload);
        raw = response?['data']?['data'] as List? ?? [];
      }

      // Fallback 2: Check embedded subEvents from selectedEvent if API returned empty
      if (raw.isEmpty && selectedEvent != null) {
        final embedded = selectedEvent['subEvents'] as List? ?? [];
        if (embedded.isNotEmpty) {
          raw = embedded;
        }
      }

      if (mounted) {
        setState(() {
          _subEventItems = raw.whereType<Map>().map<SearchableDropdownItem<String>>((s) {
            return SearchableDropdownItem(
              value: s['id']?.toString() ?? '',
              label: s['nameCode']?.toString() ?? '',
            );
          }).toList();
        });
      }
    } catch (e) {
      debugPrint('Error fetching subEvents: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingSubEvents = false);
      }
    }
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
      Get.snackbar(
        'Required Field',
        'Please select an Event Name before submitting.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final payload = <String, dynamic>{
        'tripId': widget.trip.id,
        'eventId': _selectedEventId,
        if (_selectedSubEventId != null && _selectedSubEventId!.isNotEmpty)
          'subEventId': _selectedSubEventId,
        'eventDate': _selectedDateTime.toUtc().toIso8601String(),
        'remark': _remarkController.text.trim(),
      };

      final apiService = Get.find<ApiService>();
      final response = await apiService.postJson(Endpoints.addTripEvent(), payload);

      if (response != null && (response['status'] == 'success' || response['success'] == true)) {
        if (mounted) {
          Navigator.of(context).pop();
        }
        Get.snackbar(
          'Success',
          response['message']?.toString() ?? 'Trip event and sub-event added successfully.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF16A34A),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
        );
        widget.onEventAdded?.call();
      } else {
        final errorMsg = response?['message']?.toString() ?? 'Failed to add trip event.';
        Get.snackbar(
          'Error',
          errorMsg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFDC2626),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showHistorySheet(BuildContext context) {
    final events = List<TripEvent>.from(_effectiveTripEvents)..sort((a, b) {
      final aDate = a.eventDate ?? a.raw?['createdAt']?.toString() ?? '';
      final bDate = b.eventDate ?? b.raw?['createdAt']?.toString() ?? '';
      return bDate.compareTo(aDate);
    });
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Event History',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Trip: ${widget.trip.tripNumber}',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: events.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.history_toggle_off_rounded,
                              size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 10),
                          Text(
                            'No previous events recorded for this trip.',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: events.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final event = events[index];
                        final raw = event.raw;
                        final eventName = _safeExtractEventName(raw, event.eventName) ??
                            event.eventName ??
                            'Trip Event';
                        final subEvent = _safeExtractSubEventName(raw);
                        final eventCode = _safeExtractEventCode(raw);
                        final remark = _safeExtractRemark(raw);
                        final createdBy = _safeExtractCreatedBy(raw);
                        final createdAt = _safeExtractCreatedAt(raw);

                        String formattedDate = event.eventDate ?? '—';
                        if (event.eventDate != null) {
                          try {
                            final parsed = DateTime.parse(event.eventDate!);
                            formattedDate = DateFormat('dd-MMM-yyyy hh:mm a').format(parsed);
                          } catch (_) {}
                        }

                        return CommonItemCard(
                          index: index + 1,
                          title: eventName,
                          actions: [
                            if (eventCode != null && eventCode.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: const Color(0xFFBFDBFE)),
                                ),
                                child: Text(
                                  eventCode,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1D4ED8),
                                  ),
                                ),
                              ),
                          ],
                          bodyPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Sub Event (if present)
                              if (subEvent != null && subEvent.isNotEmpty) ...[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.subdirectory_arrow_right_rounded,
                                      size: 15,
                                      color: Color(0xFF64748B),
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        subEvent,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF334155),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                              ],

                              // Remark (if present)
                              if (remark != null && remark.isNotEmpty) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.notes_rounded,
                                        size: 14,
                                        color: Color(0xFF64748B),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          remark,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF334155),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],

                              // Event Date & Created At / Created By
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 12,
                                        color: Color(0xFF94A3B8),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        formattedDate,
                                        style: const TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (createdAt != null && createdAt.isNotEmpty)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.access_time_rounded,
                                          size: 12,
                                          color: Color(0xFF94A3B8),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          createdAt,
                                          style: const TextStyle(
                                            color: Color(0xFF64748B),
                                            fontSize: 11.5,
                                          ),
                                        ),
                                        if (createdBy != null && createdBy.isNotEmpty) ...[
                                          const SizedBox(width: 4),
                                          Text(
                                            '($createdBy)',
                                            style: const TextStyle(
                                              color: Color(0xFF64748B),
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ],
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
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;
    final tripNum = widget.trip.tripNumber;
    final title = tripNum.isNotEmpty ? 'Trip Event ($tripNum)' : 'Trip Event';

    return CommonFormDialog(
      title: title,
      maxHeight: screenH * 0.88,
      maxWidth: screenW.clamp(320.0, 520.0),
      headerColor: const Color(0xFF385386),
      showCloseIcon: true,
      onClose: () => Navigator.of(context).pop(),
      headerTrailing: InkWell(
        onTap: () => _showHistorySheet(context),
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
              Icon(Icons.visibility_outlined, size: 14, color: Colors.black87),
              SizedBox(width: 4),
              Text(
                'View History',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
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
            const Icon(Icons.info_outline, size: 16, color: Color(0xFF1D4ED8)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _lastEventText,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1D4ED8),
                ),
                maxLines: 2,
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
        // Event Name Dropdown using SearchableDropdown
        SearchableDropdown<String>(
          label: 'Event Name',
          hint: 'Select Event Name',
          isRequired: true,
          isLoading: _isLoadingEvents,
          value: _selectedEventId,
          items: _eventItems,
          onChanged: _onEventSelected,
        ),

        // Sub Event Dropdown (Hidden until Event Name is selected)
        if (_selectedEventId != null) ...[
          const SizedBox(height: 16),
          SearchableDropdown<String>(
            key: ValueKey('sub_event_${_selectedEventId}_${_subEventItems.length}_$_isLoadingSubEvents'),
            label: 'Sub Event',
            hint: 'Select Sub Event',
            isRequired: false,
            isLoading: _isLoadingSubEvents,
            value: _selectedSubEventId,
            items: _subEventItems,
            onChanged: (val) {
              setState(() {
                _selectedSubEventId = val;
              });
            },
          ),
        ],

        const SizedBox(height: 16),

        // Event Date Field
        CustomTextField(
          controller: _dateTimeController,
          label: 'Event Date',
          hintText: 'Select Date & Time',
          isRequired: true,
          readOnly: true,
          onTap: _pickDateTime,
          suffixIcon: IconButton(
            icon: const Icon(Icons.calendar_month_outlined,
                size: 20, color: Color(0xFF64748B)),
            onPressed: _pickDateTime,
          ),
        ),

        const SizedBox(height: 16),

        // Remarks Field
        CustomTextField(
          controller: _remarkController,
          label: 'Remarks',
          hintText: 'Enter Remarks',
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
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
            onPressed: _isSubmitting ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: Colors.black87,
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
                      color: Colors.black87,
                    ),
                  )
                : const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 16, color: Colors.black87),
                      SizedBox(width: 6),
                      Text(
                        'Submit',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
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
