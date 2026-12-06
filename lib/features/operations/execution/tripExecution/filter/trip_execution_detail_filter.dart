import 'package:intl/intl.dart';

class TripExecutionDetailFilter {
  TripExecutionDetailFilter._();

  /// Builds query payload for trip details endpoint `/trip/details-trip/{id}`.
  static Map<String, dynamic> buildTripDetailPayload(String tripId) {
    return {
      "filters": {
        "id": tripId,
      },
      "select": {
        "id": true,
        "tripNumber": true,
        "tripEvents": true,
        "vehicle": true,
        "driver": true,
        "legBehavior": true,
        "bookingJobs": true,
        "status": {
          "select": {
            "id": true,
            "codeValue": true,
            "nameCode": true,
          },
        },
        "tripStatus": true,
        "isTranshipped": true,
        "transhipmentTrip": true,
        "transhipmentReason": true,
        "transhipmentDateTime": true,
        "source": true,
        "destination": true,
        "routeSegment": {
          "include": {
            "operationEvents": {
              "include": {
                "podDocuments": true,
              },
            },
          },
        },
      },
    };
  }

  /// Builds payload for route segment event (ARRIVE / DEPARTURE).
  static Map<String, dynamic> buildSegmentEventPayload({
    required String tripId,
    required String routeSegmentId,
    required String eventType,
    required DateTime eventDateTime,
    required String remarks,
  }) {
    return {
      "tripId": tripId,
      "routeSegmentId": routeSegmentId,
      "eventType": eventType,
      "data": {
        "eventDateTime": eventDateTime.toUtc().toIso8601String(),
        "remarks": remarks.trim(),
      },
    };
  }

  /// Builds payload for batch consignment events (LOAD / UNLOAD).
  static Map<String, dynamic> buildBatchCnEventsPayload({
    required String tripId,
    required String routeSegmentId,
    required String eventType,
    required DateTime eventDateTime,
    required String remarks,
    required List<Map<String, dynamic>> items,
    String? bayId,
  }) {
    final isLoad = eventType.toUpperCase() == 'LOAD';
    final effectiveBayId = bayId?.trim();
    final hasBay = effectiveBayId != null && effectiveBayId.isNotEmpty;
    final List<Map<String, dynamic>> dataList = items.map((item) {
      final cn = item['cnNumber']?.toString() ?? '';
      final qty = (item['qty'] as num?) ?? 1;
      final itemBayId = item['bayId']?.toString().trim();
      final finalItemBayId = (itemBayId != null && itemBayId.isNotEmpty)
          ? itemBayId
          : (hasBay ? effectiveBayId : null);
      final Map<String, dynamic> entry = isLoad
          ? {
              "cnNumber": cn,
              "loadDateTime": eventDateTime.toUtc().toIso8601String(),
              "loadQty": qty,
              "remarks": remarks.trim(),
            }
          : {
              "cnNumber": cn,
              "unloadDateTime": eventDateTime.toUtc().toIso8601String(),
              "unloadQty": qty,
              if (finalItemBayId != null) "bayId": finalItemBayId,
              "remarks": remarks.trim(),


            };
      if (item['ghus'] != null && (item['ghus'] as List).isNotEmpty) {
        entry['ghus'] = item['ghus'];
      }
      return entry;
    }).toList();

    return {
      "tripId": tripId,
      "routeSegmentId": routeSegmentId,
      "eventType": eventType.toUpperCase(),
      if (hasBay) "bayId": effectiveBayId,
      "data": dataList,
    };
  }

  /// Builds data map for damage/DEPS incident reporting.
  static Map<String, dynamic> buildDamageIncidentDataMap({
    required String effectiveCnId,
    required String docNumber,
    required String packageNumber,
    required String damagePurpose,
    required String depsType,
    required String damageType,
    required String damageSeverity,
    required String damageRemark,
    required DateTime incidentDateTime,
  }) {
    const validPurposes = ['inventory', 'receipt', 'loading', 'consolidation', 'deconsolidation'];
    final normalized = damagePurpose.trim().toLowerCase() == 'unloading'
        ? 'receipt'
        : damagePurpose.trim().toLowerCase();
    final effectivePurpose = validPurposes.contains(normalized) ? normalized : 'loading';

    return {
      'cnId': effectiveCnId,
      'damagePurpose': effectivePurpose,
      'docNumber': docNumber,
      'packageNumber': packageNumber,
      'damageRemark': damageRemark,
      'damageType': damageType,
      'damageSeverity': damageSeverity,
      'incidentDateTime': incidentDateTime.toUtc().toIso8601String(),
      'depsType': depsType,
    };
  }

  /// Builds payload for transhipment submission.
  static Map<String, dynamic> buildTranshipmentPayload({
    required String tripId,
    required String fromCity,
    required String toCity,
    required num km,
    required String vehicleId,
    required String driverId,
    required String reason,
    required DateTime transhipmentDateTime,
    String? remarks,
    num remainingKm = 0,
    required List<Map<String, dynamic>> shiftedGhus,
  }) {
    return {
      "tripId": tripId,
      "fromCity": fromCity,
      "toCity": toCity,
      "km": km,
      "vehicleId": vehicleId,
      "driverId": driverId,
      "reason": reason,
      "transhipmentDateTime": DateFormat('yyyy-MM-dd HH:mm:ss').format(transhipmentDateTime),
      "remarks": (remarks != null && remarks.trim().isNotEmpty) ? remarks.trim() : "",
      "remainingKm": remainingKm,
      "shiftedGhus": shiftedGhus,
    };
  }

  /// Builds payload for skipping/rescheduling a route segment.
  static Map<String, dynamic> buildSkipLocationPayload({
    required String tripId,
    required String routeSegmentId,
    required String reason,
  }) {
    return {
      "tripId": tripId,
      "routeSegmentId": routeSegmentId,
      "eventType": "SKIP",
      "data": {
        "reason": reason.trim(),
      },
    };
  }
}
