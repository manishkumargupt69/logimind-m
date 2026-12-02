import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import '../../constants/app_colors.dart';
import '../../widgets/dialogs/common_confirmation_dialog.dart';

enum LocationIssueType {
  none,
  gpsDisabled,
  permissionDenied,
  permissionDeniedForever,
}

class LocationService extends GetxService with WidgetsBindingObserver {
  static LocationService get instance => Get.find<LocationService>();

  // In-memory cache for 0ms synchronous read during API calls
  double? _latitude;
  double? _longitude;

  double? get latitude => _latitude;
  double? get longitude => _longitude;

  bool get hasLocation => _latitude != null && _longitude != null;

  // Reactive state for the Uber-style warning banner
  final RxBool hasLocationIssue = false.obs;
  final RxString locationIssueText = ''.obs;
  final Rx<LocationIssueType> issueType = LocationIssueType.none.obs;

  StreamSubscription<Position>? _positionSubscription;
  bool _isDialogShowing = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    // Wait until the first UI frame is drawn so Get.context and navigator are available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkAndPromptLocation();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-check silently when user returns from settings or toggles GPS
      checkAndPromptLocation(silent: true);
    }
  }

  /// Comprehensive check for both device location (GPS toggle) and app permissions
  Future<void> checkAndPromptLocation({bool silent = false}) async {
    try {
      // 1. Check if device location service (GPS) is turned ON
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        log('LocationService: Device location (GPS) is turned OFF');
        hasLocationIssue.value = true;
        issueType.value = LocationIssueType.gpsDisabled;
        locationIssueText.value = 'Device location is turned off';

        if (!silent && !_isDialogShowing) {
          _showEnableGpsDialog();
        }
        return;
      }

      // 2. Check app permission status
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        hasLocationIssue.value = true;
        issueType.value = LocationIssueType.permissionDenied;
        locationIssueText.value = 'Location permission is required';

        if (!silent) {
          // Trigger native OS dialog
          permission = await Geolocator.requestPermission();
        }
      }

      if (permission == LocationPermission.deniedForever) {
        log('LocationService: Location permission permanently denied');
        hasLocationIssue.value = true;
        issueType.value = LocationIssueType.permissionDeniedForever;
        locationIssueText.value = 'Location access is disabled in settings';

        if (!silent && !_isDialogShowing) {
          _showPermanentlyDeniedDialog();
        }
        return;
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        log('LocationService: Location permission is granted');
        hasLocationIssue.value = false;
        issueType.value = LocationIssueType.none;
        locationIssueText.value = '';
        await _startTracking();
      }
    } catch (e) {
      log('LocationService: Error checking location/permissions: $e');
    }
  }

  /// One-tap action handler when user interacts with the warning banner
  Future<void> resolveLocationIssue() async {
    switch (issueType.value) {
      case LocationIssueType.gpsDisabled:
        await Geolocator.openLocationSettings();
        break;
      case LocationIssueType.permissionDenied:
        final perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.whileInUse ||
            perm == LocationPermission.always) {
          hasLocationIssue.value = false;
          issueType.value = LocationIssueType.none;
          locationIssueText.value = '';
          await _startTracking();
        } else if (perm == LocationPermission.deniedForever) {
          hasLocationIssue.value = true;
          issueType.value = LocationIssueType.permissionDeniedForever;
          locationIssueText.value = 'Location access is disabled in settings';
          _showPermanentlyDeniedDialog();
        }
        break;
      case LocationIssueType.permissionDeniedForever:
        await Geolocator.openAppSettings();
        break;
      case LocationIssueType.none:
        break;
    }
  }

  /// Dialog 1: Prompt when device location (GPS toggle) is disabled
  void _showEnableGpsDialog() {
    if (_isDialogShowing || Get.context == null) return;
    _isDialogShowing = true;

    Get.dialog(
      CommonConfirmationDialog(
        title: 'Device Location Turned Off',
        message:
            'Location is turned off on your device. Please turn on location services in settings so Logimind can record trip activities and accurate data.',
        confirmText: 'Turn On',
        cancelText: 'Not Now',
        confirmColor: AppColors.primary,
        icon: Icons.location_off_rounded,
        iconColor: AppColors.primary,
        iconBackgroundColor: AppColors.primaryBlue3,
        onConfirm: () async {
          _isDialogShowing = false;
          await Geolocator.openLocationSettings();
        },
        onCancel: () {
          _isDialogShowing = false;
        },
      ),
      barrierDismissible: false,
    ).then((_) {
      _isDialogShowing = false;
    });
  }

  /// Dialog 2: Prompt when permission is permanently denied
  void _showPermanentlyDeniedDialog() {
    if (_isDialogShowing || Get.context == null) return;
    _isDialogShowing = true;

    Get.dialog(
      CommonConfirmationDialog(
        title: 'Location Permission Required',
        message:
            'Location access has been disabled in settings. Please enable location permission for Logimind to allow trip and activity tracking.',
        confirmText: 'Open Settings',
        cancelText: 'Not Now',
        confirmColor: AppColors.primary,
        icon: Icons.location_disabled_rounded,
        iconColor: AppColors.primary,
        iconBackgroundColor: AppColors.primaryBlue3,
        onConfirm: () async {
          _isDialogShowing = false;
          await Geolocator.openAppSettings();
        },
        onCancel: () {
          _isDialogShowing = false;
        },
      ),
      barrierDismissible: false,
    ).then((_) {
      _isDialogShowing = false;
    });
  }

  /// Starts background position stream and primes initial in-memory cache
  Future<void> _startTracking() async {
    try {
      // 1. Immediately read last known position from OS (0ms latency)
      final lastPos = await Geolocator.getLastKnownPosition();
      if (lastPos != null) {
        _latitude = lastPos.latitude;
        _longitude = lastPos.longitude;
        log('LocationService: Primed initial cache with lat: $_latitude, lng: $_longitude');
      }

      // 2. Start throttled stream (100 meters) to conserve battery
      _positionSubscription?.cancel();
      _positionSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          distanceFilter: 100, // Trigger only when device moves 100+ meters
        ),
      ).listen(
        (position) {
          _latitude = position.latitude;
          _longitude = position.longitude;
        },
        onError: (e) => log('LocationService: Stream error: $e'),
      );
    } catch (e) {
      log('LocationService: Error starting tracking: $e');
    }
  }

  /// Synchronous instant lookup for HTTP headers (0ms delay)
  Map<String, String> getHeaders() {
    if (_latitude == null || _longitude == null) {
      return const {};
    }
    return {
      'Latitude': _latitude.toString(),
      'Longitude': _longitude.toString(),
    };
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _positionSubscription?.cancel();
    super.onClose();
  }
}
