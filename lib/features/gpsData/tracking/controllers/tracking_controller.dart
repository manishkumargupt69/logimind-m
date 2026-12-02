import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/live_tracking_model.dart';
import '../models/journey_detail_model.dart';
import '../models/playback_model.dart';
import '../repositories/tracking_repository.dart';

class TrackingController extends GetxController {
  final TrackingRepository _repository;
  final MapController mapController = MapController();

  TrackingController({TrackingRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<TrackingRepository>()
                ? Get.find<TrackingRepository>()
                : TrackingRepository());

  // Observable States
  final RxBool isLoading = true.obs;
  final RxBool isSilentLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final Rxn<TrackingSummary> summary = Rxn<TrackingSummary>();

  // Lists
  final RxList<Vehicle> allVehicles = <Vehicle>[].obs;
  final RxList<Vehicle> filteredVehicles = <Vehicle>[].obs;

  // Selected Filter States
  final RxString selectedStatus = 'All'.obs; // All, Running, Stopped, No GPS, Offline
  final RxString searchQuery = ''.obs;

  // Panel state and advanced dynamic filters
  final RxBool isPanelExpanded = false.obs;
  final RxString selectedCustomer = 'All'.obs;
  final RxString selectedOwner = 'All'.obs;
  final RxString selectedProvider = 'All'.obs;
  final RxString selectedGpsFilter = 'All'.obs;
  final RxString selectedSegment = 'All'.obs;
  final RxString selectedTraffic = 'All'.obs;

  // Date range filters
  final Rxn<DateTime> startDate = Rxn<DateTime>();
  final Rxn<DateTime> endDate = Rxn<DateTime>();
  final RxBool isSatelliteMode = false.obs;

  // Helper method deduplicating unique option extraction across fleet vehicles
  List<String> _getUniqueFleetOptions(String Function(Vehicle) selector) {
    final names = allVehicles
        .map(selector)
        .where((val) => val.trim().isNotEmpty)
        .toSet()
        .toList();
    if (names.isEmpty) return ['All'];
    names.insert(0, 'All');
    return names;
  }

  List<String> get customerNames => _getUniqueFleetOptions((v) => v.customerName);
  List<String> get ownerNames => _getUniqueFleetOptions((v) => v.owner);
  List<String> get gpsProviders => _getUniqueFleetOptions((v) => v.gpsProvider);
  List<String> get vehicleSegments => _getUniqueFleetOptions((v) => v.vehicleSegment);
  List<String> get fleetTraffics => _getUniqueFleetOptions((v) => v.fleet);

  List<String> get vehicleStatuses {
    final names = allVehicles.map((v) => v.status).where((s) => s.isNotEmpty).toSet().toList();
    if (names.isEmpty) return ['All', 'Running', 'Stopped', 'Offline'];
    if (!names.contains('All')) names.insert(0, 'All');
    return names;
  }

  final Rxn<Vehicle> selectedVehicle = Rxn<Vehicle>();

  // --- Playback / History Observable States ---
  final RxBool isPlaybackActive = false.obs;
  final RxBool isPlaybackPlaying = false.obs;
  final RxBool isPlaybackLoaded = false.obs;
  final RxBool isPlaybackExpanded = false.obs;
  final RxBool isPlaybackFetching = false.obs;
  final RxString playbackErrorMessage = ''.obs;

  final RxDouble playbackProgress = 0.0.obs; // 0.0 to 1.0 (Slider percent)
  final RxInt playbackSpeedMultiplier = 1.obs; // 1x, 2x, 5x, 10x
  final RxInt playbackCurrentSpeed = 0.obs; // km/h
  final RxString playbackCurrentTime = ''.obs; // Running time display
  final RxString playbackKmDone = '0.00'.obs;
  final RxString playbackKmLeft = '0.00'.obs;

  // Custom date filters inside Playback sheet (Defaults to Last 24 Hours)
  final Rx<DateTime> playbackFromDate = DateTime.now().subtract(const Duration(hours: 24)).obs;
  final Rx<DateTime> playbackToDate = DateTime.now().obs;

  final RxList<LatLng> playbackPathPoints = <LatLng>[].obs;
  final RxList<PlaybackRoutePoint> playbackRoutePoints = <PlaybackRoutePoint>[].obs;
  final Rxn<PlaybackData> playbackData = Rxn<PlaybackData>();
  final Rxn<LatLng> playbackVehiclePosition = Rxn<LatLng>();

  Timer? _playbackTimer;

  String formatDateTimeForApi(DateTime dt) {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dt);
  }

  Future<void> fetchPlaybackData({
    required String vehicleId,
    required String vehicleNo,
    required String fromDate,
    required String toDate,
  }) async {
    isPlaybackFetching.value = true;
    playbackErrorMessage.value = '';
    stopPlayback();

    try {
      final parsed = await _repository.getPlaybackData(
        vehicleId: vehicleId,
        vehicleNo: vehicleNo,
        fromDate: fromDate,
        toDate: toDate,
      );

      if (parsed != null && parsed.status == 'success') {
        playbackData.value = parsed.data;
        final route = parsed.data?.route ?? [];
        playbackRoutePoints.value = route;

        if (route.isNotEmpty) {
          playbackPathPoints.value = route.map((r) => LatLng(r.lat, r.lng)).toList();
          playbackVehiclePosition.value = playbackPathPoints.first;
          playbackProgress.value = 0.0;
          playbackCurrentSpeed.value = route.first.speed.round();
          playbackCurrentTime.value = route.first.time;
          final totalDist = parsed.data?.summary.totalDistanceKm ?? 0.0;
          playbackKmDone.value = '0.00';
          playbackKmLeft.value = totalDist.toStringAsFixed(2);
          isPlaybackLoaded.value = true;
          isPlaybackActive.value = true;

          _fitBoundsToRoute();
        } else {
          playbackPathPoints.clear();
          playbackVehiclePosition.value = null;
          isPlaybackLoaded.value = false;
          playbackErrorMessage.value = 'No route points found for this range.';
        }
      } else {
        playbackErrorMessage.value = parsed?.message ?? 'Failed to load playback data';
        isPlaybackLoaded.value = false;
      }
    } catch (e) {
      log('Error fetching playback data: $e');
      playbackErrorMessage.value = 'Network error: Failed to fetch playback data.';
      isPlaybackLoaded.value = false;
    } finally {
      isPlaybackFetching.value = false;
    }
  }

  void _fitBoundsToRoute() {
    if (playbackPathPoints.isEmpty) return;
    try {
      if (playbackPathPoints.length == 1) {
        mapController.move(playbackPathPoints.first, 15.0);
        return;
      }
      double minLat = playbackPathPoints.first.latitude;
      double maxLat = playbackPathPoints.first.latitude;
      double minLng = playbackPathPoints.first.longitude;
      double maxLng = playbackPathPoints.first.longitude;

      for (final p in playbackPathPoints) {
        if (p.latitude < minLat) minLat = p.latitude;
        if (p.latitude > maxLat) maxLat = p.latitude;
        if (p.longitude < minLng) minLng = p.longitude;
        if (p.longitude > maxLng) maxLng = p.longitude;
      }

      final bounds = LatLngBounds(
        LatLng(minLat, minLng),
        LatLng(maxLat, maxLng),
      );
      mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(50),
        ),
      );
    } catch (e) {
      log('Error fitting bounds: $e');
    }
  }

  // Animation player core tick logic with constant smooth intervals
  void startPlayback() {
    if (!isPlaybackLoaded.value) return;
    isPlaybackPlaying.value = true;
    _playbackTimer?.cancel();
    _playbackTimer = Timer.periodic(
        const Duration(milliseconds: 200),
        (timer) {
          if (playbackProgress.value >= 1.0) {
            pausePlayback();
            return;
          }
          final double step = 0.005 * playbackSpeedMultiplier.value;
          playbackProgress.value = (playbackProgress.value + step).clamp(0.0, 1.0);
          updateVehicleAnimationPosition();
        }
    );
  }

  void pausePlayback() {
    isPlaybackPlaying.value = false;
    _playbackTimer?.cancel();
  }

  void stopPlayback() {
    pausePlayback();
    playbackProgress.value = 0.0;
    updateVehicleAnimationPosition();
  }

  void setPlaybackSpeed(int multiplier) {
    playbackSpeedMultiplier.value = multiplier;
    if (isPlaybackPlaying.value) {
      startPlayback();
    }
  }

  // Update animated vehicle coordinates & telemetry values
  void updateVehicleAnimationPosition() {
    if (playbackPathPoints.isEmpty) return;
    final double totalPoints = (playbackPathPoints.length - 1).toDouble();
    if (totalPoints <= 0) return;

    final double targetIndexFloat = playbackProgress.value * totalPoints;
    final int index = targetIndexFloat.floor().clamp(0, playbackPathPoints.length - 1);
    final double fraction = targetIndexFloat - index;

    final totalDist = playbackData.value?.summary.totalDistanceKm ?? 0.0;
    final double progressPercent = playbackProgress.value;
    final double done = progressPercent * totalDist;
    final double left = (totalDist - done).clamp(0.0, totalDist);
    playbackKmDone.value = done.toStringAsFixed(2);
    playbackKmLeft.value = left.toStringAsFixed(2);

    if (index >= playbackPathPoints.length - 1) {
      playbackVehiclePosition.value = playbackPathPoints.last;
      if (playbackRoutePoints.isNotEmpty) {
        playbackCurrentSpeed.value = playbackRoutePoints.last.speed.round();
        playbackCurrentTime.value = playbackRoutePoints.last.time;
      }
      return;
    }

    // Interpolate coordinates between path nodes
    final p1 = playbackPathPoints[index];
    final p2 = playbackPathPoints[index + 1];
    final double lat = p1.latitude + (p2.latitude - p1.latitude) * fraction;
    final double lng = p1.longitude + (p2.longitude - p1.longitude) * fraction;
    playbackVehiclePosition.value = LatLng(lat, lng);

    if (playbackRoutePoints.length > index) {
      final rPoint = playbackRoutePoints[index];
      playbackCurrentSpeed.value = rPoint.speed.round();
      playbackCurrentTime.value = rPoint.time;
    }

    final double currentZoom = mapController.camera.zoom;
    mapController.move(LatLng(lat, lng), currentZoom);
  }

  void seekPlayback(double value) {
    playbackProgress.value = value;
    updateVehicleAnimationPosition();
    if (playbackVehiclePosition.value != null) {
      final double currentZoom = mapController.camera.zoom;
      mapController.move(playbackVehiclePosition.value!, currentZoom);
    }
  }

  void exitPlaybackMode() {
    stopPlayback();
    isPlaybackActive.value = false;
    isPlaybackLoaded.value = false;
    isPlaybackExpanded.value = false;
    playbackPathPoints.clear();
    playbackRoutePoints.clear();
    playbackVehiclePosition.value = null;
    playbackData.value = null;
    playbackErrorMessage.value = '';
  }

  // --- Bottom Sheet Open States ---
  final RxBool isDetailsSheetOpen = false.obs;

  // --- Journey Details API States ---
  final RxBool isJourneyLoading = false.obs;
  final RxString journeyErrorMessage = ''.obs;
  final Rxn<JourneyData> journeyData = Rxn<JourneyData>();

  Future<void> fetchJourneyDetails({
    required String vehicleId,
    required String vehicleNo,
    required String fromDate,
    required String toDate,
  }) async {
    isJourneyLoading.value = true;
    journeyErrorMessage.value = '';
    journeyData.value = null;

    try {
      final parsed = await _repository.getJourneyDetails(
        vehicleId: vehicleId,
        vehicleNo: vehicleNo,
        fromDate: fromDate,
        toDate: toDate,
      );
      if (parsed != null && parsed.status == 'success') {
        journeyData.value = parsed.data;
      } else {
        journeyErrorMessage.value = parsed?.message ?? 'Failed to fetch journey details';
      }
    } catch (e) {
      log('Error fetching journey details: $e');
      journeyErrorMessage.value = 'Failed to load journey details. Please try again.';
    } finally {
      isJourneyLoading.value = false;
    }
  }

  Timer? _pollingTimer;

  @override
  void onInit() {
    super.onInit();
    fetchLiveTracking(showFullLoader: true);
    startAutoRefresh();
  }

  @override
  void onClose() {
    _pollingTimer?.cancel();
    super.onClose();
  }

  // Active Silent Background Operations Poller
  void startAutoRefresh() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      fetchLiveTracking(showFullLoader: false);
    });
  }

  // Live tracking connection using TrackingRepository
  Future<void> fetchLiveTracking({bool showFullLoader = false}) async {
    if (showFullLoader) {
      isLoading.value = true;
      errorMessage.value = '';
    } else {
      isSilentLoading.value = true;
    }

    try {
      final parsedData = await _repository.getLiveTracking();
      if (parsedData != null && parsedData.status == 'success') {
        summary.value = parsedData.summary;
        allVehicles.value = parsedData.vehicles;
        applyFilters();
      } else {
        errorMessage.value = parsedData?.message ?? 'Failed to load tracking data';
      }
    } catch (e) {
      log('Live Tracking Error: $e');
      errorMessage.value = 'Network / connection lost to server. Please try again.';
    } finally {
      isLoading.value = false;
      isSilentLoading.value = false;
    }
  }

  void applyFilters() {
    List<Vehicle> results = List.from(allVehicles);

    // 1. Filter by Search Query
    if (searchQuery.value.trim().isNotEmpty) {
      final query = searchQuery.value.toLowerCase().trim();
      results = results.where((v) => v.vehicleNo.toLowerCase().contains(query)).toList();
    }

    // 2. Filter by Status Badge Selection (Running, Stopped, No GPS, Offline)
    if (selectedStatus.value != 'All') {
      results = results.where((vehicle) {
        final bool isNoGps = vehicle.gpsStatus.toLowerCase() == 'no gps';
        final bool isOffline = vehicle.status.toLowerCase() == 'offline';

        switch (selectedStatus.value) {
          case 'No GPS':
            return isNoGps;
          case 'Offline':
            return isOffline;
          case 'Running':
            return !isNoGps && !isOffline && vehicle.speed > 0 && vehicle.ignition;
          case 'Stopped':
            return !isNoGps && !isOffline && vehicle.speed == 0 && !vehicle.ignition;
          default:
            return true;
        }
      }).toList();
    }

    // 3. Filter by Customer Name (Fleet)
    if (selectedCustomer.value != 'All') {
      results = results.where((v) => v.customerName == selectedCustomer.value).toList();
    }

    // 4. Filter by Owner
    if (selectedOwner.value != 'All') {
      results = results.where((v) => v.owner == selectedOwner.value).toList();
    }

    // 5. Filter by GPS Provider
    if (selectedProvider.value != 'All') {
      results = results.where((v) => v.gpsProvider == selectedProvider.value).toList();
    }

    // 6. Filter by GPS Status Dropdown
    if (selectedGpsFilter.value != 'All') {
      results = results.where((v) {
        final isNoGps = v.gpsStatus.toLowerCase() == 'no gps';
        if (selectedGpsFilter.value == 'GPS Active') return !isNoGps;
        if (selectedGpsFilter.value == 'No GPS') return isNoGps;
        return true;
      }).toList();
    }

    // 7. Filter by Vehicle Segment
    if (selectedSegment.value != 'All') {
      results = results.where((v) => v.vehicleSegment == selectedSegment.value).toList();
    }

    // 8. Filter by Fleet Traffic
    if (selectedTraffic.value != 'All') {
      results = results.where((v) => v.fleet == selectedTraffic.value).toList();
    }

    // 9. Filter by Date Range (Start Date & End Date)
    if (startDate.value != null || endDate.value != null) {
      results = results.where((v) {
        try {
          final cleanDateStr = v.statusDate.replaceAll(RegExp(r'\s+'), ' ');
          DateTime? vehicleDate = DateTime.tryParse(cleanDateStr);

          if (vehicleDate == null) {
            final parts = cleanDateStr.split(' ');
            if (parts.length >= 3) {
              final day = int.tryParse(parts[0]);
              final monthStr = parts[1].toLowerCase();
              int? month;
              final months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
              for (int i = 0; i < months.length; i++) {
                if (monthStr.startsWith(months[i])) {
                  month = i + 1;
                  break;
                }
              }
              int? year = int.tryParse(parts[2]);
              if (year != null && year < 100) year += 2000;
              if (day != null && month != null && year != null) {
                vehicleDate = DateTime(year, month, day);
              }
            }
          }

          if (vehicleDate == null) return true;

          if (startDate.value != null) {
            final start = DateTime(startDate.value!.year, startDate.value!.month, startDate.value!.day);
            final check = DateTime(vehicleDate.year, vehicleDate.month, vehicleDate.day);
            if (check.isBefore(start)) return false;
          }
          if (endDate.value != null) {
            final end = DateTime(endDate.value!.year, endDate.value!.month, endDate.value!.day, 23, 59, 59);
            final check = DateTime(vehicleDate.year, vehicleDate.month, vehicleDate.day);
            if (check.isAfter(end)) return false;
          }
        } catch (_) {}
        return true;
      }).toList();
    }

    filteredVehicles.value = results;
  }

  void clearAllFilters() {
    selectedCustomer.value = 'All';
    selectedOwner.value = 'All';
    selectedProvider.value = 'All';
    selectedGpsFilter.value = 'All';
    selectedSegment.value = 'All';
    selectedTraffic.value = 'All';
    selectedStatus.value = 'All';
    searchQuery.value = '';
    startDate.value = null;
    endDate.value = null;
    applyFilters();
  }

  void selectStatusFilter(String status) {
    selectedStatus.value = status;
    applyFilters();
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  void focusOnVehicle(Vehicle vehicle) {
    selectedVehicle.value = vehicle;
    if (vehicle.isLocationValid) {
      mapController.move(LatLng(vehicle.lat, vehicle.lng), 22.5);
    } else {
      Get.snackbar(
        'GPS Warning',
        'Vehicle ${vehicle.vehicleNo} has no valid satellite coordinates currently.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber.shade800,
        colorText: Colors.white,
      );
    }
  }

  Color getVehicleColor(Vehicle vehicle) {
    if (vehicle.gpsStatus.toLowerCase() == 'no gps') {
      return Colors.grey.shade600;
    }
    if (vehicle.status.toLowerCase() == 'offline') {
      return Colors.orange.shade700;
    }
    if (vehicle.speed > 0 && vehicle.ignition) {
      return Colors.green.shade600;
    }
    return Colors.red.shade600;
  }
}
