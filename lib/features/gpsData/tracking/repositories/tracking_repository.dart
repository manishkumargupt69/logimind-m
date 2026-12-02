import 'dart:developer';
import 'package:get/get.dart';
import '../../../../core/services/api/api_service.dart';
import '../../../../core/services/api/endpoints.dart';
import '../models/live_tracking_model.dart';
import '../models/journey_detail_model.dart';
import '../models/playback_model.dart';

/// Repository for the Tracking / GPS Data module.
/// Encapsulates data layer operations and network requests following the MVVM pattern.
class TrackingRepository {
  final ApiService _apiService;

  TrackingRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  ApiService get apiService => _apiService;

  /// Fetches live GPS tracking data for all active fleet vehicles
  Future<LiveTrackingResponse?> getLiveTracking() async {
    try {
      final response = await _apiService.getJson(Endpoints.liveTracking());
      if (response != null && response['status'] == 'success') {
        return LiveTrackingResponse.fromJson(response);
      }
    } catch (e) {
      log('TrackingRepository.getLiveTracking error: $e');
      rethrow;
    }
    return null;
  }

  /// Fetches historical journey events (stoppages, alerts, movements)
  Future<JourneyDetailResponse?> getJourneyDetails({
    required String vehicleId,
    required String vehicleNo,
    required String fromDate,
    required String toDate,
  }) async {
    final payload = {
      'vehicleId': vehicleId,
      'vehicleNo': vehicleNo,
      'fromDate': fromDate,
      'toDate': toDate,
    };
    try {
      final response = await _apiService.postJson(Endpoints.playbackDetail(), payload);
      if (response != null && response['status'] == 'success') {
        return JourneyDetailResponse.fromJson(response);
      }
    } catch (e) {
      log('TrackingRepository.getJourneyDetails error: $e');
      rethrow;
    }
    return null;
  }

  /// Fetches GPS playback path points, telemetry, and summary stats
  Future<PlaybackResponse?> getPlaybackData({
    required String vehicleId,
    required String vehicleNo,
    required String fromDate,
    required String toDate,
  }) async {
    final payload = {
      'vehicleId': vehicleId,
      'vehicleNo': vehicleNo,
      'fromDate': fromDate,
      'toDate': toDate,
    };
    try {
      final response = await _apiService.postJson(Endpoints.playback(), payload);
      if (response != null && response['status'] == 'success') {
        return PlaybackResponse.fromJson(response);
      }
    } catch (e) {
      log('TrackingRepository.getPlaybackData error: $e');
      rethrow;
    }
    return null;
  }
}
