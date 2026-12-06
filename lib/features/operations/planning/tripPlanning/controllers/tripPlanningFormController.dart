import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/features/operations/planning/tripPlanning/controllers/tripPlanningController.dart';
import '../models/tripPlanningModels.dart';
import '../repositories/trip_planning_repository.dart';

class TripPlanningFormController extends GetxController {
  final TripPlanningRepository _repository = Get.isRegistered<TripPlanningRepository>()
      ? Get.find<TripPlanningRepository>()
      : Get.put(TripPlanningRepository());

  // Step 1 Parameter Tracking for Change Detection
  String? _originalTransportMode;
  List<String> _originalLegBehaviours = [];
  String? _originalSource;
  String? _originalDestination;
  String? _originalVehicleTypeId;
  String? _originalOwnershipType;
  String? _originalVehicleId;
  String? _originalDriverId;
  String? _originalTripSheetId;

  // Edit Mode properties
  final RxnString editingTripId = RxnString();
  bool get isEditing => editingTripId.value != null;
  final RxBool isFromAddTrip = false.obs;
  bool _isPrefilling = false;
  final RxSet<String> originalJobIds = <String>{}.obs;
  final RxString tripNumber = ''.obs;

  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxString errorMessage = ''.obs;

  final Rxn<Map<String, dynamic>> selectedVehicleTypeData = Rxn<Map<String, dynamic>>();
  final RxInt totalRouteDurationSeconds = 0.obs;
  // Raw route locations for coordinate lookups
  List rawRouteLocations = [];

  // Optimized Route Planning stops & calculations
  final RxList<RoutePlanningStop> routeStopsList = <RoutePlanningStop>[].obs;
  final RxDouble totalRouteDistance = 0.0.obs;
  final RxString totalRouteDuration = ''.obs;
  final RxDouble peakLoadWeight = 0.0.obs;

  final RxList<LatLng> polylinePoints = <LatLng>[].obs;

  // Stepper navigation
  final RxInt currentStep = 0.obs;

  // Selected values
  final RxString selectedTransportMode = ''.obs;
  final RxList<String> selectedLegBehaviours = <String>[].obs;
  final RxnString selectedSource = RxnString();
  final Rxn<Map<String, dynamic>> selectedSourceData = Rxn<Map<String, dynamic>>();
  final RxnString selectedDestination = RxnString();
  final Rxn<Map<String, dynamic>> selectedDestinationData = Rxn<Map<String, dynamic>>();
  final RxList<String> selectedVias = <String>[].obs;
  final RxList<Map<String, dynamic>> selectedViaOptionsData = <Map<String, dynamic>>[].obs;
  final RxnString selectedOwnershipType = RxnString();
  final RxnString selectedVehicleTypeId = RxnString();
  final RxnString selectedVehicleId = RxnString();
  final Rxn<Map<String, dynamic>> selectedVehicleData = Rxn<Map<String, dynamic>>();
  final RxnString selectedDriverId = RxnString();
  final RxString driverName = ''.obs;
  late final TextEditingController driverController = TextEditingController();
  final RxnString selectedTripSheetId = RxnString();
  final Rxn<DateTime> selectedTripPlanStartDate = Rxn<DateTime>();
  DateTime? _originalTripPlanStartDate;

  // Track active dropdown to show background color only when selecting
  final RxString activeDropdown = ''.obs;

  final RxList<Map<String, dynamic>> transportModesList = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> legBehavioursList = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> locationList = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> vehicleTypesList = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> ownershipTypesList = <Map<String, dynamic>>[].obs;
  final RxList<TripBookingJob> eligibleJobs = <TripBookingJob>[].obs;
  final RxList<TripBookingJob> plannedJobs = <TripBookingJob>[].obs; // Holds persisted scanned/planned jobs
  final RxList<TripBookingJob> originalPrefilledJobs = <TripBookingJob>[].obs; // Holds original jobs in edit mode

  // Selected jobs and calculations
  final RxSet<String> selectedJobIds = <String>{}.obs;
  final RxDouble totalWeight = 0.0.obs;
  final RxDouble totalVolume = 0.0.obs;

  // Step 2 Tabs and Selection
  final RxInt selectedJobTab = 0.obs; // 0 for Eligible, 1 for Scanned
  final RxSet<String> eligibleTabSelection = <String>{}.obs;
  final RxSet<String> scannedTabSelection = <String>{}.obs;

  void scanSelectedJobs() {
    if (eligibleTabSelection.isNotEmpty) {
      final jobsToPlan = eligibleJobs.where((j) => eligibleTabSelection.contains(j.id)).toList();
      for (var job in jobsToPlan) {
        if (!plannedJobs.any((pj) => pj.id == job.id)) {
          plannedJobs.add(job);
        }
      }
      eligibleJobs.removeWhere((j) => eligibleTabSelection.contains(j.id));
      eligibleTabSelection.clear();
      routeStopsList.clear();
      polylinePoints.clear();
      selectedJobTab.value = 2; // Switch to Planned tab
      optimizeAndPlanRoute(); // Recalculate route sequence
    }
  }

  void revertSelectedJobs() {
    if (scannedTabSelection.isNotEmpty) {
      final jobsToRevert = plannedJobs.where((j) => scannedTabSelection.contains(j.id)).toList();
      plannedJobs.removeWhere((j) => scannedTabSelection.contains(j.id));
      for (var job in jobsToRevert) {
        if (!eligibleJobs.any((ej) => ej.id == job.id)) {
          eligibleJobs.add(job);
        }
      }
      scannedTabSelection.clear();
      routeStopsList.clear();
      polylinePoints.clear();
      selectedJobTab.value = 0; // Switch to Eligible tab
      optimizeAndPlanRoute(); // Recalculate route sequence
    }
  }

  // Advanced Filters State
  final TextEditingController quickSearchController = TextEditingController();
  final RxString quickSearchText = ''.obs;
  Timer? _searchDebounce;

  final RxnString filterJobNameId = RxnString();
  final RxnString filterJobNameValue = RxnString();

  final RxList<String> filterBookingIds = <String>[].obs;
  final RxList<Map<String, dynamic>> filterBookingOptionsData = <Map<String, dynamic>>[].obs;

  final RxList<String> filterCnIds = <String>[].obs;
  final RxList<Map<String, dynamic>> filterCnOptionsData = <Map<String, dynamic>>[].obs;

  final RxnString filterCustomerId = RxnString();
  final RxnString filterCustomerValue = RxnString();

  final RxnString filterConsigneeId = RxnString();
  final RxnString filterConsigneeValue = RxnString();

  bool get hasActiveFilters =>
      filterJobNameId.value != null ||
          filterBookingIds.isNotEmpty ||
          filterCnIds.isNotEmpty ||
          filterCustomerId.value != null ||
          filterConsigneeId.value != null;

  void debouncedFetchEligibleJobs() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      fetchEligibleJobs();
    });
  }

  @override
  void onClose() {
    quickSearchController.dispose();
    _searchDebounce?.cancel();
    super.onClose();
  }

  @override
  void onInit() {
    super.onInit();
    
    // Set edit mode immediately from arguments if present
    if (Get.arguments != null) {
      if (Get.arguments is TripPlanningRecord) {
        editingTripId.value = (Get.arguments as TripPlanningRecord).id;
      } else if (Get.arguments is String) {
        editingTripId.value = Get.arguments as String;
      } else if (Get.arguments is Map && (Get.arguments as Map)['isFromAddTrip'] == true) {
        isFromAddTrip.value = true;
      }
    }

    loadInitialData();

    // Keep selectedJobIds in sync with plannedJobs and recalculate totals
    ever(plannedJobs, (_) {
      selectedJobIds.assignAll(plannedJobs.map((j) => j.id));
      recalculateTotals();
    });

    // Clear selected vehicle data when selected ID is cleared
    ever(selectedVehicleTypeId, (val) {
      if (_isPrefilling) return;
      if (val == null) {
        selectedVehicleTypeData.value = null;
      }
    });

    // Clear selected vehicle and driver when selectedOwnershipType changes
    ever(selectedOwnershipType, (type) {
      if (_isPrefilling) return;
      selectedVehicleId.value = null;
      selectedVehicleData.value = null;
      selectedDriverId.value = null;
      driverName.value = '';
      driverController.text = '';
      selectedTripSheetId.value = null;
    });

    // Clear selected vehicle details when selected ID is cleared
    ever(selectedVehicleId, (val) {
      if (_isPrefilling) return;
      if (val == null) {
        selectedVehicleData.value = null;
        selectedDriverId.value = null;
        driverName.value = '';
        driverController.text = '';
        selectedTripSheetId.value = null;
      }
    });

    // Re-fetch jobs whenever filters change (suspended during prefill to avoid clearing selection)
    ever(selectedTransportMode, (_) {
      if (_isPrefilling) return;
      fetchEligibleJobs();
    });
    ever(selectedLegBehaviours, (_) {
      if (_isPrefilling) return;
      fetchEligibleJobs();
    });
    ever(selectedSource, (_) {
      if (_isPrefilling) return;
      fetchEligibleJobs();
    });
    ever(selectedDestination, (_) {
      if (_isPrefilling) return;
      fetchEligibleJobs();
    });
    ever(selectedVias, (_) {
      if (_isPrefilling) return;
      fetchEligibleJobs();
    });
  }

  Future<void> loadInitialData() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await Future.wait([
        fetchLocations(),
        fetchVehicleTypes(),
        fetchOwnershipTypes(),
        fetchTransportModes(),
        fetchLegBehaviours(),
      ]);

      if (editingTripId.value != null) {
        await loadTripDetails(editingTripId.value!);
      } else if (isFromAddTrip.value && Get.arguments is Map) {
        await _initFromAddTrip(Get.arguments as Map);
      }
    } catch (e) {
      debugPrint('TripPlanningFormController.loadInitialData error: $e');
      errorMessage.value = 'Failed to load form data: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _initFromAddTrip(Map args) async {
    _isPrefilling = true;
    try {
      final initialJobs = (args['initialJobs'] as List?)
              ?.map((j) => j is TripBookingJob ? j : TripBookingJob.fromJson(Map<String, dynamic>.from(j)))
              .toList() ??
          <TripBookingJob>[];

      if (initialJobs.isNotEmpty) {
        final firstJob = initialJobs.first;
        if (firstJob.mode != null && firstJob.mode!.trim().isNotEmpty) {
          selectedTransportMode.value = firstJob.mode!.trim();
        } else {
          selectedTransportMode.value = 'Road';
        }

        if (firstJob.legBehavior != null && firstJob.legBehavior!.trim().isNotEmpty) {
          selectedLegBehaviours.assignAll([firstJob.legBehavior!.trim()]);
        } else {
          selectedLegBehaviours.assignAll(['Pickup and Delivery']);
        }

        if (args['transportMode'] != null && args['transportMode'].toString().isNotEmpty) {
          selectedTransportMode.value = args['transportMode'].toString();
        }
        if (args['legBehaviour'] != null && args['legBehaviour'].toString().isNotEmpty) {
          selectedLegBehaviours.assignAll([args['legBehaviour'].toString()]);
        }
        if (args['source'] != null && args['source'].toString().isNotEmpty) {
          selectedSource.value = args['source'].toString();
          if (args['sourceData'] is Map<String, dynamic>) {
            selectedSourceData.value = args['sourceData'];
          } else if (args['sourceData'] is Map) {
            selectedSourceData.value = Map<String, dynamic>.from(args['sourceData']);
          }
        } else if (firstJob.from != null && firstJob.from!.isNotEmpty) {
          selectedSource.value = firstJob.from;
        }
        if (args['destination'] != null && args['destination'].toString().isNotEmpty) {
          selectedDestination.value = args['destination'].toString();
          if (args['destinationData'] is Map<String, dynamic>) {
            selectedDestinationData.value = args['destinationData'];
          } else if (args['destinationData'] is Map) {
            selectedDestinationData.value = Map<String, dynamic>.from(args['destinationData']);
          }
        } else if (firstJob.to != null && firstJob.to!.isNotEmpty) {
          selectedDestination.value = firstJob.to;
        }
        if (args['startDate'] is DateTime) {
          selectedTripPlanStartDate.value = args['startDate'];
        } else {
          selectedTripPlanStartDate.value = DateTime.now();
        }
        _originalSource = selectedSource.value;
        _originalDestination = selectedDestination.value;
        _originalTransportMode = selectedTransportMode.value;
        _originalLegBehaviours = List<String>.from(selectedLegBehaviours);
        _originalTripPlanStartDate = selectedTripPlanStartDate.value;

        plannedJobs.assignAll(initialJobs);
        originalPrefilledJobs.assignAll(initialJobs);
        originalJobIds.assignAll(initialJobs.map((j) => j.id));
        selectedJobIds.assignAll(initialJobs.map((j) => j.id));

        selectedJobTab.value = 1; // Tab 1: Scanned Jobs
        recalculateTotals();
      }
    } catch (e) {
      debugPrint('Error initializing trip from Add Trip: $e');
    } finally {
      _isPrefilling = false;
    }
  }

  Future<void> loadTripDetails(String id) async {
    _isPrefilling = true;
    try {
      final tripData = await _repository.fetchTripDetails(id);

      if (tripData != null) {
        // 1. Prefill Step 1 Fields
        selectedTransportMode.value = (tripData['mode'] ?? '').toString();
          if (tripData['legBehavior'] is List) {
            selectedLegBehaviours.assignAll(
              (tripData['legBehavior'] as List).map((e) => e.toString()).toList(),
            );
          }
          selectedSource.value = tripData['source']?.toString();
          if (tripData['sourceLocation'] is Map) {
            selectedSourceData.value = Map<String, dynamic>.from(tripData['sourceLocation']);
          } else if (tripData['sourceBranch'] is Map) {
            selectedSourceData.value = Map<String, dynamic>.from(tripData['sourceBranch']);
          }
          selectedDestination.value = tripData['destination']?.toString();
          if (tripData['destinationLocation'] is Map) {
            selectedDestinationData.value = Map<String, dynamic>.from(tripData['destinationLocation']);
          } else if (tripData['destinationBranch'] is Map) {
            selectedDestinationData.value = Map<String, dynamic>.from(tripData['destinationBranch']);
          }
          if (tripData['via'] != null) {
            if (tripData['via'] is List) {
              final list = (tripData['via'] as List).map((e) => e.toString()).toList();
              selectedVias.assignAll(list);
              selectedViaOptionsData.assignAll(list.map((e) => {'branchName': e}));
            } else if (tripData['via'].toString().isNotEmpty) {
              final val = tripData['via'].toString();
              selectedVias.assignAll([val]);
              selectedViaOptionsData.assignAll([{'branchName': val}]);
            } else {
              selectedVias.clear();
              selectedViaOptionsData.clear();
            }
          } else {
            selectedVias.clear();
            selectedViaOptionsData.clear();
          }
          final ownershipVal = tripData['ownershipType'];
          if (ownershipVal is Map) {
            selectedOwnershipType.value = ownershipVal['codeValue']?.toString() ?? ownershipVal['id']?.toString();
          } else {
            selectedOwnershipType.value = ownershipVal?.toString();
          }

          final vehicleTypeVal = tripData['vehicleType'];
          if (vehicleTypeVal is Map) {
            selectedVehicleTypeId.value = vehicleTypeVal['id']?.toString();
            selectedVehicleTypeData.value = Map<String, dynamic>.from(vehicleTypeVal);
          } else {
            selectedVehicleTypeId.value = tripData['vehicleTypeId']?.toString();
            selectedVehicleTypeData.value = null;
          }

          final vehicleVal = tripData['vehicle'];
          if (vehicleVal is Map) {
            selectedVehicleId.value = vehicleVal['id']?.toString();
            selectedVehicleData.value = Map<String, dynamic>.from(vehicleVal);
          } else {
            selectedVehicleId.value = tripData['vehicleId']?.toString();
            selectedVehicleData.value = null;
          }

          final driverVal = tripData['driver'];
          if (driverVal is Map) {
            selectedDriverId.value = driverVal['id']?.toString();
            driverName.value = driverVal['nameCode']?.toString() ?? driverVal['name']?.toString() ?? '';
          } else {
            selectedDriverId.value = tripData['driverId']?.toString();
            driverName.value = '';
          }
          driverController.text = driverName.value;

          selectedTripSheetId.value = tripData['tripSheetId']?.toString() ?? tripData['settlementId']?.toString();

          if (tripData['tripPlanStartDate'] != null) {
            selectedTripPlanStartDate.value = DateTime.tryParse(tripData['tripPlanStartDate'].toString());
            _originalTripPlanStartDate = selectedTripPlanStartDate.value;
          } else {
            selectedTripPlanStartDate.value = null;
            _originalTripPlanStartDate = null;
          }

          // Capture original values for change detection
          _originalTransportMode = selectedTransportMode.value;
          _originalLegBehaviours = List<String>.from(selectedLegBehaviours);
          _originalSource = selectedSource.value;
          _originalDestination = selectedDestination.value;
          _originalVehicleTypeId = selectedVehicleTypeId.value;
          _originalOwnershipType = selectedOwnershipType.value;
          _originalVehicleId = selectedVehicleId.value;
          _originalDriverId = selectedDriverId.value;
          _originalTripSheetId = selectedTripSheetId.value;

          // 2. Fetch eligible jobs and prefill selected ones
          final jobsList = tripData['bookingJobs'] as List?;
          if (jobsList != null) {
            final List<TripBookingJob> fetchedJobs = [];
            final Set<String> jobIds = {};

            for (var j in jobsList) {
              final job = TripBookingJob.fromJson(Map<String, dynamic>.from(j));
              fetchedJobs.add(job);
              jobIds.add(job.id);
            }

            // Capture the original jobs and IDs for diff comparison
            originalJobIds.assignAll(jobIds);
            originalPrefilledJobs.assignAll(fetchedJobs);
            plannedJobs.assignAll(fetchedJobs);

            // First load all eligible jobs for this route
            await fetchEligibleJobs();

            selectedJobTab.value = 2; // Default active tab to Planned in Edit mode
          }

          // 3. Load prefilled Route segments (Stops)
          final segments = tripData['routeSegment'] as List?;
          if (segments != null) {
            final List<RoutePlanningStop> stops = [];
            final sortedSegments = List<Map<String, dynamic>>.from(
                segments.map((e) => Map<String, dynamic>.from(e))
            )..sort((a, b) => (a['sequence'] ?? 0).compareTo(b['sequence'] ?? 0));

            for (int i = 0; i < sortedSegments.length; i++) {
              final seg = sortedSegments[i];
              final isLastSegment = i == sortedSegments.length - 1;

              double distKm = ((seg['distance'] as num?)?.toDouble() ?? 0.0) / 1000.0;
              int durSec = (seg['duration'] as num?)?.toInt() ?? 0;

              // Fallback calculation if the saved values are 0
              if (!isLastSegment && distKm == 0 && durSec == 0) {
                final nextSeg = sortedSegments[i + 1];
                final lat1 = (seg['lat'] as num?)?.toDouble() ?? 0.0;
                final lng1 = (seg['lng'] as num?)?.toDouble() ?? 0.0;
                final lat2 = (nextSeg['lat'] as num?)?.toDouble() ?? 0.0;
                final lng2 = (nextSeg['lng'] as num?)?.toDouble() ?? 0.0;

                if (lat1 != 0 && lng1 != 0 && lat2 != 0 && lng2 != 0) {
                  distKm = _calculateDistance(lat1, lng1, lat2, lng2);
                  final double avgSpeed = distKm < 50.0 ? 30.0 : 60.0;
                  durSec = (distKm / avgSpeed * 3600.0).round();
                }
              }

              stops.add(RoutePlanningStop(
                locationName: seg['location']?.toString() ?? '',
                latitude: (seg['lat'] as num?)?.toDouble() ?? 0.0,
                longitude: (seg['lng'] as num?)?.toDouble() ?? 0.0,
                loadWeight: (seg['pickupWeight'] as num?)?.toDouble() ?? 0.0,
                unloadWeight: (seg['deliveryWeight'] as num?)?.toDouble() ?? 0.0,
                balanceWeight: (seg['balanceWeight'] as num?)?.toDouble() ?? 0.0,
                distanceKm: distKm,
                durationSeconds: durSec,
                loadCNs: (seg['loadCns'] as List?)?.map((e) => parseGcNumber(e) ?? '').where((e) => e.isNotEmpty).join(', ') ?? '-',
                unloadCNs: (seg['unloadCns'] as List?)?.map((e) => parseGcNumber(e) ?? '').where((e) => e.isNotEmpty).join(', ') ?? '-',
                eta: isLastSegment ? '- (0)' : '${_formatDuration(durSec)} (${distKm.toStringAsFixed(2)})',
                isBranch: seg['sequence'] == 1 || seg['sequence'] == segments.length, // Check if start or end stop
              ));
            }
            routeStopsList.assignAll(stops);

            totalRouteDistance.value = (tripData['routeKm'] as num?)?.toDouble() ?? 0.0;
            totalRouteDuration.value = tripData['routeEta']?.toString() ?? '';
            totalRouteDurationSeconds.value = (tripData['routeEtaSeconds'] as num?)?.toInt() ?? 0;

            double maxWeight = 0.0;
            for (var stop in stops) {
              if (stop.balanceWeight > maxWeight) {
                maxWeight = stop.balanceWeight;
              }
            }
            peakLoadWeight.value = maxWeight;
          }
        }
    } catch (e) {
      debugPrint('Error prefilling trip details: $e');
    } finally {
      _isPrefilling = false;
    }
  }

  bool didStep1ParametersChange() {
    if (!isEditing) return true; // Always fetch if creating a new trip

    // Check if transport mode changed
    if (selectedTransportMode.value != _originalTransportMode) return true;

    // Check if leg behaviors changed (order-independent comparison)
    if (selectedLegBehaviours.length != _originalLegBehaviours.length) return true;
    final currentLegs = selectedLegBehaviours.toSet();
    final originalLegs = _originalLegBehaviours.toSet();
    if (currentLegs.difference(originalLegs).isNotEmpty) return true;

    // Check if source, destination, or vehicle type changed
    if (selectedSource.value != _originalSource) return true;
    if (selectedDestination.value != _originalDestination) return true;
    if (selectedVehicleTypeId.value != _originalVehicleTypeId) return true;
    if (selectedOwnershipType.value != _originalOwnershipType) return true;
    if (selectedVehicleId.value != _originalVehicleId) return true;
    if (selectedDriverId.value != _originalDriverId) return true;
    if (selectedTripSheetId.value != _originalTripSheetId) return true;
    if (selectedTripPlanStartDate.value != _originalTripPlanStartDate) return true;

    return false; // No changes detected
  }

  bool didSelectedJobsChange() {
    if (!isEditing) return true; // Always optimize if creating a new trip

    // Check if the number of selected jobs changed
    if (selectedJobIds.length != originalJobIds.length) return true;

    // Check if there are differences between current and original selections
    final diff = selectedJobIds.difference(originalJobIds);
    if (diff.isNotEmpty) return true;

    return false; // No changes in job selection detected
  }

  Future<void> fetchLocations() async {
    try {
      final list = await _repository.fetchLocations();
      if (list.isNotEmpty) {
        locationList.assignAll(list);
      }
    } catch (e) {
      debugPrint('fetchLocations error: $e');
    }
  }

  Future<void> fetchVehicleTypes() async {
    try {
      final all = await _repository.fetchVehicleTypes();
      if (all.isNotEmpty) {
        vehicleTypesList.assignAll(all);
      }
    } catch (e) {
      debugPrint('fetchVehicleTypes error: $e');
    }
  }

  Future<void> fetchOwnershipTypes() async {
    try {
      final list = await _repository.fetchOwnershipTypes();
      if (list.isNotEmpty) {
        ownershipTypesList.assignAll(list);
      } else {
        // Fallback to static values if API returns empty
        ownershipTypesList.assignAll([
          {"codeValue": "Own", "description": "Own"},
          {"codeValue": "Dedicated", "description": "Dedicated"},
          {"codeValue": "Market", "description": "Market"},
        ]);
      }
    } catch (e) {
      debugPrint('fetchOwnershipTypes error: $e');
      // Fallback on API exception
      ownershipTypesList.assignAll([
        {"codeValue": "Own", "description": "Own"},
        {"codeValue": "Dedicated", "description": "Dedicated"},
        {"codeValue": "Market", "description": "Market"},
      ]);
    }
  }

  Future<void> fetchTransportModes() async {
    transportModesList.assignAll([
      {"codeValue": "Road", "description": "Road"},
      {"codeValue": "Air", "description": "Air"},
      {"codeValue": "Rail", "description": "Rail"},
      {"codeValue": "Sea", "description": "Sea"},
    ]);
    if (selectedTransportMode.value.isEmpty && transportModesList.isNotEmpty) {
      selectedTransportMode.value = 'Road';
    }
  }

  Future<void> fetchLegBehaviours() async {
    try {
      final list = await _repository.fetchLegBehaviours();
      if (list.isNotEmpty) {
        legBehavioursList.assignAll(list);
      } else {
        // Fallback to static values
        legBehavioursList.assignAll([
          {"codeValue": "Pickup", "description": "Pickup"},
          {"codeValue": "Linehaul", "description": "Linehaul"},
          {"codeValue": "Delivery", "description": "Delivery"},
          {"codeValue": "Pickup and Delivery", "description": "Pickup and Delivery"},
        ]);
      }
    } catch (e) {
      debugPrint('fetchLegBehaviours error: $e');
      legBehavioursList.assignAll([
        {"codeValue": "Pickup", "description": "Pickup"},
        {"codeValue": "Linehaul", "description": "Linehaul"},
        {"codeValue": "Delivery", "description": "Delivery"},
        {"codeValue": "Pickup and Delivery", "description": "Pickup and Delivery"},
      ]);
    } finally {
      // Leave selectedLegBehaviours empty by default so the user must select it manually.
      if (selectedLegBehaviours.isEmpty && legBehavioursList.isNotEmpty) {
        // Do not pre-select any leg behavior
      }
    }
  }

  Future<void> fetchEligibleJobs() async {
    if (selectedSource.value == null || selectedDestination.value == null) {
      eligibleJobs.clear();
      recalculateTotals();
      return;
    }

    try {
      final src = _cleanLocationName(selectedSource.value);
      final dest = _cleanLocationName(selectedDestination.value);

      // Root level payload parameters
      final Map<String, dynamic> payload = {
        "mode": selectedTransportMode.value,
        "source": src,
        "destination": dest,
        "via": selectedVias.toList(),
        "legBehavior": selectedLegBehaviours.toList()
      };

      // Add advanced filters directly at the root level of the payload
      if (filterJobNameId.value != null && filterJobNameId.value!.isNotEmpty) {
        payload["jobName"] = filterJobNameId.value;
      }

      if (filterBookingIds.isNotEmpty) {
        payload["bookingRequest"] = {
          "id": {"in": filterBookingIds.toList()}
        };
      }

      if (filterCnIds.isNotEmpty) {
        final brFilter = payload["bookingRequest"] as Map<String, dynamic>? ?? {};
        payload["bookingRequest"] = {
          ...brFilter,
          "gcId": {"in": filterCnIds.toList()}
        };
      }

      if (filterCustomerId.value != null) {
        final brFilter = payload["bookingRequest"] as Map<String, dynamic>? ?? {};
        payload["bookingRequest"] = {
          ...brFilter,
          "customerId": {"equals": filterCustomerId.value}
        };
      }

      if (filterConsigneeId.value != null) {
        final brFilter = payload["bookingRequest"] as Map<String, dynamic>? ?? {};
        payload["bookingRequest"] = {
          ...brFilter,
          "consigneeId": {"equals": filterConsigneeId.value}
        };
      }

      final query = quickSearchController.text.trim();
      if (query.isNotEmpty) {
        payload["OR"] = [
          {"jobName": {"contains": query}},
          {"bookingRequest": {"bookingNo": {"contains": query}}},
          {"bookingRequest": {"gcNumber": {"contains": query}}}
        ];
      }

      final response = await _repository.fetchEligibleJobs(payload);

      if (response != null && response['status'] == 'success') {
        final List rawJobs = response['data'] ?? [];
        final list = rawJobs
            .map((e) => TripBookingJob.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        final filteredList = list
            .where((job) => !plannedJobs.any((pj) => pj.id == job.id))
            .toList();

        // Re-inject original prefilled jobs that are not currently planned (meaning they were reverted)
        for (var originalJob in originalPrefilledJobs) {
          if (!plannedJobs.any((pj) => pj.id == originalJob.id)) {
            if (!filteredList.any((j) => j.id == originalJob.id)) {
              filteredList.add(originalJob);
            }
          }
        }

        eligibleJobs.assignAll(filteredList);

        // Store route locations meta-data for coordinates lookup later
        rawRouteLocations = response['meta']?['routeLocations'] ?? [];
      } else {
        eligibleJobs.clear();
        rawRouteLocations = [];
      }
    } catch (e) {
      debugPrint('fetchEligibleJobs error: $e');
      eligibleJobs.clear();
      rawRouteLocations = [];
    } finally {
      eligibleTabSelection.clear();
      scannedTabSelection.clear();
      recalculateTotals();
    }
  }

  void clearFilters() {
    filterJobNameId.value = null;
    filterJobNameValue.value = null;
    filterBookingIds.clear();
    filterBookingOptionsData.clear();
    filterCnIds.clear();
    filterCnOptionsData.clear();
    filterCustomerId.value = null;
    filterCustomerValue.value = null;
    filterConsigneeId.value = null;
    filterConsigneeValue.value = null;
    quickSearchController.clear();
    quickSearchText.value = '';
    fetchEligibleJobs();
  }

  void resetEntireForm() {
    // 1) Clear advanced filters and search text
    filterJobNameId.value = null;
    filterJobNameValue.value = null;
    filterBookingIds.clear();
    filterBookingOptionsData.clear();
    filterCnIds.clear();
    filterCnOptionsData.clear();
    filterCustomerId.value = null;
    filterCustomerValue.value = null;
    filterConsigneeId.value = null;
    filterConsigneeValue.value = null;
    quickSearchController.clear();
    quickSearchText.value = '';

    // 2) Reset Step 1 main parameters
    selectedTransportMode.value = 'Road';
    selectedSource.value = null;
    selectedSourceData.value = null;
    selectedDestination.value = null;
    selectedDestinationData.value = null;
    selectedLegBehaviours.clear();
    selectedVias.clear();
    selectedViaOptionsData.clear();
    selectedVehicleTypeId.value = null;
    selectedOwnershipType.value = null;
    selectedVehicleId.value = null;
    selectedVehicleData.value = null;
    selectedDriverId.value = null;
    selectedTripSheetId.value = null;

    // 3) Reset jobs state and return to Step 1 (0)
    eligibleJobs.clear();
    plannedJobs.clear();
    originalPrefilledJobs.clear();
    selectedJobIds.clear();
    selectedJobTab.value = 0;
    eligibleTabSelection.clear();
    scannedTabSelection.clear();
    rawRouteLocations = [];
    currentStep.value = 0; // Redirects back to "Set Trip Parameters" step

    recalculateTotals();
  }

  Future<void> optimizeAndPlanRoute() async {
    isLoading.value = true;
    try {
      final cleanSrcName = _cleanLocationName(selectedSource.value);
      final cleanDestName = _cleanLocationName(selectedDestination.value);

      debugPrint("=== [DEBUG] ROUTE PLANNING COORDINATES MATCHING ===");
      debugPrint("Selected Source: ${selectedSource.value}");
      debugPrint("Selected Destination: ${selectedDestination.value}");
      debugPrint("Cleaned Source Search Term: '$cleanSrcName'");
      debugPrint("Cleaned Destination Search Term: '$cleanDestName'");
      debugPrint("Available Raw Route Locations count: ${rawRouteLocations.length}");

      final srcCoords = _getCoordinates(cleanSrcName, rawRouteLocations);
      var destCoords = _getCoordinates(cleanDestName, rawRouteLocations);
      destCoords ??= srcCoords;

      debugPrint("Found Source Coordinates: $srcCoords");
      debugPrint("Found Destination Coordinates: $destCoords");

      if (srcCoords == null || destCoords == null) {
        throw 'Source or Destination coordinates not found in route locations.\n'
            'Source Coords found: ${srcCoords != null}, Destination Coords found: ${destCoords != null}.';
      }

      // 1. Build intermediate points directly from planned jobs
      final allMiddlePoints = _buildMergedRouteLocationsFromJobs();
      final List<Map<String, double>> intermediateCoords = allMiddlePoints.map((pt) {
        return {'lat': (pt['lat'] as num).toDouble(), 'lng': (pt['lng'] as num).toDouble()};
      }).toList();

      // 2. Add Start Point: loads only jobs starting at the Start Branch (S)
      final List<String> startLoadCns = [];
      double startLoadWt = 0.0;
      for (var job in plannedJobs) {
        if (_isJobLoadedAtStartBranch(job, cleanSrcName)) {
          startLoadWt += job.totalWeight;
          if (job.gcNumber != null && job.gcNumber!.trim().isNotEmpty) {
            startLoadCns.add(job.gcNumber!.trim());
          }
        }
      }
      final startPoint = {
        'locationName': cleanSrcName,
        'lat': srcCoords['lat']!,
        'lng': srcCoords['lng']!,
        'pickupWeight': startLoadWt,
        'deliveryWeight': 0.0,
        'loadCns': startLoadCns.toSet().toList(),
        'unloadCns': <String>[],
      };

      // 3. Add End Point: unloads jobs delivering to End Branch or not unloaded at intermediate stops
      final Set<String> intermediateUnloadedCns = {};
      for (var pt in allMiddlePoints) {
        final List<String> unloads = List<String>.from(pt['unloadCns'] ?? []);
        intermediateUnloadedCns.addAll(unloads);
      }

      final List<String> endUnloadCns = [];
      double endUnloadWt = 0.0;
      for (var job in plannedJobs) {
        final cn = job.gcNumber?.trim();
        final isUnloadedAtIntermediate = cn != null && cn.isNotEmpty && intermediateUnloadedCns.contains(cn);
        if (!isUnloadedAtIntermediate) {
          endUnloadWt += job.totalWeight;
          if (cn != null && cn.isNotEmpty) {
            endUnloadCns.add(cn);
          }
        }
      }
      final endPoint = {
        'locationName': cleanDestName,
        'lat': destCoords['lat']!,
        'lng': destCoords['lng']!,
        'pickupWeight': 0.0,
        'deliveryWeight': endUnloadWt,
        'loadCns': <String>[],
        'unloadCns': endUnloadCns.toSet().toList(),
      };

      // 4. Call DevLoginetra Route Optimize API if intermediate points exist
      List optimizedPoints = [];
      if (intermediateCoords.isNotEmpty) {
        final optimizePayload = {
          "start_location": srcCoords,
          "end_location": destCoords,
          "locations": intermediateCoords,
        };
        optimizedPoints = await _repository.optimizeRoute(optimizePayload);
      }

      // 5. Resolve ordered intermediate points
      final List<Map<String, dynamic>> orderedMiddlePoints = [];
      final Set<int> usedMiddleIndices = {};

      if (optimizedPoints.isNotEmpty) {
        for (var pt in optimizedPoints) {
          final double lat = double.tryParse(pt['lat']?.toString() ?? pt['latitude']?.toString() ?? '') ?? 0.0;
          final double lng = double.tryParse(pt['lng']?.toString() ?? pt['longitude']?.toString() ?? '') ?? 0.0;

          int bestMatchIndex = -1;
          double bestDist = double.infinity;
          for (int m = 0; m < allMiddlePoints.length; m++) {
            if (usedMiddleIndices.contains(m)) continue;
            final mPt = allMiddlePoints[m];
            final d = ((mPt['lat'] as num) - lat).abs() + ((mPt['lng'] as num) - lng).abs();
            if (d < 0.005 && d < bestDist) {
              bestDist = d;
              bestMatchIndex = m;
            }
          }

          if (bestMatchIndex != -1) {
            orderedMiddlePoints.add(allMiddlePoints[bestMatchIndex]);
            usedMiddleIndices.add(bestMatchIndex);
          }
        }
      }

      // Ensure EVERY intermediate point is preserved (never drop any waypoint)
      for (int m = 0; m < allMiddlePoints.length; m++) {
        if (!usedMiddleIndices.contains(m)) {
          orderedMiddlePoints.add(allMiddlePoints[m]);
          usedMiddleIndices.add(m);
        }
      }

      final List<Map<String, dynamic>> pathPoints = [
        startPoint,
        ...orderedMiddlePoints,
        endPoint,
      ];

      // Validate the optimized route sequence
      final bool isValid = _validateRouteSequence(pathPoints);
      if (!isValid) {
        final fallbackPath = _buildDefaultSequencedPath(
          startPoint,
          allMiddlePoints,
          endPoint,
        );
        if (fallbackPath != null) {
          pathPoints.clear();
          pathPoints.addAll(fallbackPath);

          Get.snackbar(
            'Warning',
            'Optimized route had invalid load/unload sequence. Applied default pickup-delivery sequence.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.orangeAccent,
            colorText: Colors.white,
            icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
            duration: const Duration(seconds: 5),
          );
        }
      }

      // Build intermediate waypoints string for Ola Maps using pathPoints
      final List<String> waypointStrings = [];
      for (int i = 1; i < pathPoints.length - 1; i++) {
        final pt = pathPoints[i];
        waypointStrings.add('${pt['lat']},${pt['lng']}');
      }
      final String waypointsParam = waypointStrings.join('|');

      // 2. Call Ola Maps Directions API
      final String origin = '${srcCoords['lat']},${srcCoords['lng']}';
      final String destination = '${destCoords['lat']},${destCoords['lng']}';

      final olaRes = await _repository.fetchOlaDirections(
        origin: origin,
        destination: destination,
        waypointsParam: waypointsParam,
      );

      List legs = [];
      bool useFallbackDirections = false;
      String? encodedPolyline;

      final olaStatus = olaRes?['status']?.toString().toUpperCase();
      if (olaRes == null || olaStatus != 'SUCCESS' || (olaRes['routes'] as List).isEmpty) {
        debugPrint("Ola Maps Directions failed or returned error. Falling back to straight-line distance calculations.");
        useFallbackDirections = true;
      } else {
        final route = olaRes['routes'][0];
        legs = route['legs'] ?? [];
        final rawPoly = route['overview_polyline'] ?? route['overviewPolyline'] ?? route['polyline'];
        if (rawPoly is Map) {
          encodedPolyline = rawPoly['points']?.toString();
        } else if (rawPoly is String) {
          encodedPolyline = rawPoly;
        }
      }

      // 3. Build sequence table data & calculations
      final List<RoutePlanningStop> stops = [];
      double currentWeight = 0.0;
      double maxWeight = 0.0;
      double totalDistance = 0.0;
      int totalDurationSeconds = 0;

      for (int i = 0; i < pathPoints.length; i++) {
        final pt = pathPoints[i];
        final stopName = pt['locationName'] ?? 'N/A';
        final double loadWt = pt['pickupWeight'] as double? ?? 0.0;
        final List<String> loadCNsList = List<String>.from(pt['loadCns'] ?? []);
        final double unloadWt = pt['deliveryWeight'] as double? ?? 0.0;
        final List<String> unloadCNsList = List<String>.from(pt['unloadCns'] ?? []);

        currentWeight += loadWt - unloadWt;
        if (currentWeight > maxWeight) {
          maxWeight = currentWeight;
        }
        String eta = '- (0)';
        double distKm = 0.0;
        int durSec = 0;
        if (!useFallbackDirections && i < legs.length) {
          final leg = legs[i];
          distKm = _parseDistance(leg['distance']) / 1000.0;
          durSec = _parseDuration(leg['duration']);
        } else {
          // Fallback Haversine Calculation to next stop
          if (i < pathPoints.length - 1) {
            final nextPt = pathPoints[i + 1];
            distKm = _calculateDistance(
              double.tryParse(pt['lat']?.toString() ?? '') ?? 0.0,
              double.tryParse(pt['lng']?.toString() ?? '') ?? 0.0,
              double.tryParse(nextPt['lat']?.toString() ?? '') ?? 0.0,
              double.tryParse(nextPt['lng']?.toString() ?? '') ?? 0.0,
            );
            // Smart average speed: 30 km/h for short city routes, 60 km/h for long highway trips
            final double avgSpeed = distKm < 50.0 ? 30.0 : 60.0;
            durSec = (distKm / avgSpeed * 3600.0).round();
          }
        }
        totalDistance += distKm;
        totalDurationSeconds += durSec;
        if (i < pathPoints.length - 1) {
          eta = '${_formatDuration(durSec)} (${distKm.toStringAsFixed(2)})';
        } else {
          eta = '-';
        }
        stops.add(RoutePlanningStop(
          locationName: stopName,
          eta: eta,
          distanceKm: distKm,
          durationSeconds: durSec,
          loadWeight: loadWt,
          loadCNs: loadCNsList.isNotEmpty ? loadCNsList.join(', ') : '-',
          unloadWeight: unloadWt,
          unloadCNs: unloadCNsList.isNotEmpty ? unloadCNsList.join(', ') : '-',
          balanceWeight: currentWeight,
          isBranch: i == 0 || i == pathPoints.length - 1,
          latitude: double.tryParse(pt['lat']?.toString() ?? '') ?? 0.0,
          longitude: double.tryParse(pt['lng']?.toString() ?? '') ?? 0.0,
        ));
      }

      routeStopsList.assignAll(stops);
      totalRouteDistance.value = totalDistance;
      totalRouteDuration.value = _formatDuration(totalDurationSeconds);
      totalRouteDurationSeconds.value = totalDurationSeconds;
      peakLoadWeight.value = maxWeight;
      // Decode and save polyline points for exact road routing on the map
      if (!useFallbackDirections && encodedPolyline != null && encodedPolyline.trim().isNotEmpty) {
        polylinePoints.assignAll(_decodePolyline(encodedPolyline.trim()));
      } else {
        // Fallback: connect stop coordinates directly
        polylinePoints.assignAll(stops.map((s) => LatLng(s.latitude, s.longitude)));
      }

    } catch (e) {
      debugPrint('optimizeAndPlanRoute error: $e');
      showCommonDialog(
        title: 'Route Planning Error',
        message: 'Could not optimize and plan route: $e',
        isError: true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Map<String, double>? _extractLatAndLng(dynamic item) {
    if (item is! Map) return null;
    dynamic rawLat = item['latitude'] ?? item['lat'];
    dynamic rawLng = item['longitude'] ?? item['lng'];

    if (rawLat == null || rawLng == null) {
      final sub = item['branch'] ?? item['hub'] ?? item['customer'] ?? item['location'] ?? item['point'];
      if (sub is Map) {
        rawLat ??= sub['latitude'] ?? sub['lat'];
        rawLng ??= sub['longitude'] ?? sub['lng'];
      }
    }

    if (rawLat != null && rawLng != null) {
      final dLat = double.tryParse(rawLat.toString());
      final dLng = double.tryParse(rawLng.toString());
      if (dLat != null && dLng != null && (dLat != 0.0 || dLng != 0.0)) {
        return {'lat': dLat, 'lng': dLng};
      }
    }
    return null;
  }

  String _normalizeLocString(String val) {
    var s = val.toLowerCase().trim();
    if (s.contains('gurugram')) {
      s = s.replaceAll('gurugram', 'gurgaon');
    }
    if (s.contains('bengaluru')) {
      s = s.replaceAll('bengaluru', 'bangalore');
    }
    if (s.contains('mumbai')) {
      s = s.replaceAll('mumbai', 'bombay');
    }
    if (s.contains('kolkata')) {
      s = s.replaceAll('kolkata', 'calcutta');
    }
    if (s.contains('chennai')) {
      s = s.replaceAll('chennai', 'madras');
    }
    return s;
  }

  bool _matchesLocationName(dynamic item, String targetName) {
    if (item is! Map) return false;
    final target = targetName.toLowerCase().trim();
    if (target.isEmpty) return false;
    final normTarget = _normalizeLocString(target);

    final candidates = [
      item['input'],
      item['label'],
      item['branchName'],
      item['nameCode'],
      item['name'],
      item['locationName'],
      item['city'],
      item['cityName'],
      item['branch']?['branchName'],
      item['branch']?['name'],
      item['branch']?['nameCode'],
      item['hub']?['hubName'],
      item['hub']?['name'],
      item['customer']?['name'],
      item['customer']?['customerName'],
    ];

    for (var c in candidates) {
      if (c == null) continue;
      final s = c.toString().toLowerCase().trim();
      if (s.isEmpty) continue;
      final normS = _normalizeLocString(s);
      if (s == target ||
          s.contains(target) ||
          target.contains(s) ||
          normS == normTarget ||
          normS.contains(normTarget) ||
          normTarget.contains(normS)) {
        return true;
      }
    }
    return false;
  }

  Map<String, double>? _getCoordinates(String name, List locations) {
    if (name.trim().isEmpty) return null;
    final normalizedTarget = name.toLowerCase().trim();
    final normTarget = _normalizeLocString(normalizedTarget);

    // Hub specific overrides (prevent DB records with bad geocoding from causing discrepancies with Web)
    if (normTarget == 'gurgaon' || normTarget == 'gurugram' || normTarget == 'ggn') {
      return {'lat': 28.4575, 'lng': 77.0263};
    }
    if (normTarget == 'new delhi gpo' || normTarget == 'delhi gpo') {
      return {'lat': 28.4575, 'lng': 77.0263};
    }

    // 1. Try selectedSourceData / selectedDestinationData / selectedViaOptionsData
    if (selectedSource.value != null && _matchesLocationName({'name': selectedSource.value}, normalizedTarget)) {
      final coords = _extractLatAndLng(selectedSourceData.value);
      if (coords != null) return coords;
    }
    if (selectedDestination.value != null && _matchesLocationName({'name': selectedDestination.value}, normalizedTarget)) {
      final coords = _extractLatAndLng(selectedDestinationData.value);
      if (coords != null) return coords;
    }
    for (var via in selectedViaOptionsData) {
      if (_matchesLocationName(via, normalizedTarget)) {
        final coords = _extractLatAndLng(via);
        if (coords != null) return coords;
      }
    }

    // 2. Try rawRouteLocations (API meta)
    for (var loc in locations) {
      if (_matchesLocationName(loc, normalizedTarget)) {
        final coords = _extractLatAndLng(loc);
        if (coords != null) return coords;
      }
    }

    // 3. Try locationList (search-location API)
    for (var loc in locationList) {
      if (_matchesLocationName(loc, normalizedTarget)) {
        final coords = _extractLatAndLng(loc);
        if (coords != null) return coords;
      }
    }

    // 4. Try plannedJobs and eligibleJobs
    final allJobs = [...plannedJobs, ...eligibleJobs];
    for (var job in allJobs) {
      final jobFrom = _cleanLocationName(job.from).toLowerCase().trim();
      final jobSrcAddr = _cleanLocationName(job.sourceLocationAddress).toLowerCase().trim();
      final jobConsignorAddr = _cleanLocationName(job.consignorAddress).toLowerCase().trim();
      if ((jobFrom.isNotEmpty && _matchesLocationName({'name': jobFrom}, normalizedTarget)) ||
          (jobSrcAddr.isNotEmpty && _matchesLocationName({'name': jobSrcAddr}, normalizedTarget)) ||
          (jobConsignorAddr.isNotEmpty && _matchesLocationName({'name': jobConsignorAddr}, normalizedTarget))) {
        final lat = job.sourceLatitude ?? job.consignorLatitude;
        final lng = job.sourceLongitude ?? job.consignorLongitude;
        if (lat != null && lng != null && (lat != 0.0 || lng != 0.0)) {
          return {'lat': lat, 'lng': lng};
        }
      }

      final jobTo = _cleanLocationName(job.to).toLowerCase().trim();
      final jobDestAddr = _cleanLocationName(job.destinationLocationAddress).toLowerCase().trim();
      final jobConsigneeAddr = _cleanLocationName(job.consigneeAddress).toLowerCase().trim();
      if ((jobTo.isNotEmpty && _matchesLocationName({'name': jobTo}, normalizedTarget)) ||
          (jobDestAddr.isNotEmpty && _matchesLocationName({'name': jobDestAddr}, normalizedTarget)) ||
          (jobConsigneeAddr.isNotEmpty && _matchesLocationName({'name': jobConsigneeAddr}, normalizedTarget))) {
        final lat = job.destinationLatitude ?? job.consigneeLatitude;
        final lng = job.destinationLongitude ?? job.consigneeLongitude;
        if (lat != null && lng != null && (lat != 0.0 || lng != 0.0)) {
          return {'lat': lat, 'lng': lng};
        }
      }
    }

    // 5. Failsafe static coordinates for dev testing/demo
    final staticCoords = <String, Map<String, double>>{
      'gurugram': {'lat': 28.4575, 'lng': 77.0263},
      'gurgaon': {'lat': 28.4575, 'lng': 77.0263},
      'ggn': {'lat': 28.4575, 'lng': 77.0263},
      'new delhi gpo': {'lat': 28.4575, 'lng': 77.0263},
      'mumbai branch': {'lat': 19.0333594, 'lng': 73.10241119999999},
      'bengaluru branch': {'lat': 13.0411301, 'lng': 77.6191131},
      'mumbai': {'lat': 18.9582347, 'lng': 72.8319514},
      'bombay': {'lat': 18.9582347, 'lng': 72.8319514},
      'bengaluru': {'lat': 12.9628957, 'lng': 77.57754},
      'bangalore': {'lat': 12.9628957, 'lng': 77.57754},
      'pune office': {'lat': 18.5204, 'lng': 73.8567},
      'pune': {'lat': 18.5204, 'lng': 73.8567},
      'jaipur': {'lat': 26.9124, 'lng': 75.7873},
      'new delhi': {'lat': 28.6139, 'lng': 77.2090},
      'delhi': {'lat': 28.6139, 'lng': 77.2090},
      'noida': {'lat': 28.5355, 'lng': 77.3910},
      'greater noida': {'lat': 28.4744, 'lng': 77.5040},
      'faridabad': {'lat': 28.4089, 'lng': 77.3178},
      'ghaziabad': {'lat': 28.6692, 'lng': 77.4538},
      'ahmedabad': {'lat': 23.0225, 'lng': 72.5714},
      'surat': {'lat': 21.1702, 'lng': 72.8311},
      'hyderabad': {'lat': 17.3850, 'lng': 78.4867},
      'secunderabad': {'lat': 17.4399, 'lng': 78.4983},
      'chennai': {'lat': 13.0827, 'lng': 80.2707},
      'madras': {'lat': 13.0827, 'lng': 80.2707},
      'kolkata': {'lat': 22.5726, 'lng': 88.3639},
      'calcutta': {'lat': 22.5726, 'lng': 88.3639},
      'lucknow': {'lat': 26.8467, 'lng': 80.9462},
      'kanpur': {'lat': 26.4499, 'lng': 80.3319},
      'nagpur': {'lat': 21.1458, 'lng': 79.0882},
      'indore': {'lat': 22.7196, 'lng': 75.8577},
      'bhopal': {'lat': 23.2599, 'lng': 77.4126},
      'chandigarh': {'lat': 30.7333, 'lng': 76.7794},
      'patna': {'lat': 25.5941, 'lng': 85.1376},
      'vadodara': {'lat': 22.3072, 'lng': 73.1812},
    };

    for (var entry in staticCoords.entries) {
      final key = entry.key;
      final normKey = _normalizeLocString(key);
      if (normalizedTarget == key ||
          normalizedTarget.contains(key) ||
          key.contains(normalizedTarget) ||
          normTarget == normKey ||
          normTarget.contains(normKey) ||
          normKey.contains(normTarget)) {
        return entry.value;
      }
    }

    return null;
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const p = 0.017453292519943295; // Pi / 180
    final a = 0.5 - cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lng2 - lng1) * p)) / 2;
    return 12742 * asin(sqrt(a)); // Returns distance in KM
  }

  double _parseDistance(dynamic dist) {
    if (dist == null) return 0.0;
    if (dist is num) return dist.toDouble();
    if (dist is Map) {
      final val = dist['value'] ?? dist['meters'] ?? dist['text'];
      if (val != null) {
        return double.tryParse(val.toString()) ?? 0.0;
      }
    }
    return double.tryParse(dist.toString()) ?? 0.0;
  }

  int _parseDuration(dynamic dur) {
    if (dur == null) return 0;
    if (dur is num) return dur.toInt();
    if (dur is Map) {
      final val = dur['value'] ?? dur['seconds'] ?? dur['text'];
      if (val != null) {
        return int.tryParse(val.toString()) ?? 0;
      }
    }
    return int.tryParse(dur.toString()) ?? 0;
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        if (index >= len) return points;
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        if (index >= len) return points;
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }

  String _cleanLocationName(String? fullVal) {
    if (fullVal == null) return '';
    final idx = fullVal.indexOf('(');
    if (idx != -1) {
      return fullVal.substring(0, idx).trim();
    }
    return fullVal.trim();
  }

  bool validateRouteOptions() {
    if (selectedTransportMode.value.trim().isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select Transport Mode.',
        isError: true,
      );
      return false;
    }

    if (selectedLegBehaviours.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select Leg Behaviour.',
        isError: true,
      );
      return false;
    }

    if (selectedSource.value == null || selectedSource.value!.trim().isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select Source.',
        isError: true,
      );
      return false;
    }

    if (selectedDestination.value == null || selectedDestination.value!.trim().isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select Destination.',
        isError: true,
      );
      return false;
    }

    if (selectedVehicleTypeId.value == null || selectedVehicleTypeId.value!.trim().isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select Vehicle Type.',
        isError: true,
      );
      return false;
    }

    return true;
  }

  void navigateToStep2() {
    if (!validateRouteOptions()) return;
    currentStep.value = 1;
  }

  void nextStep() async {
    if (currentStep.value == 0) {
      if (!validateRouteOptions()) return;

      isLoading.value = true;
      try {
        await fetchEligibleJobs();
        selectedJobTab.value = 0; // Switch to Eligible tab after search completes
        currentStep.value = 1;
      } catch (e) {
        showCommonDialog(
          title: 'Error',
          message: 'Failed to fetch jobs: $e',
          isError: true,
        );
      } finally {
        isLoading.value = false;
      }
    } else if (currentStep.value == 1) {
      if (selectedJobIds.isEmpty) {
        showCommonDialog(
          title: 'Validation Error',
          message: 'Please scan at least one job.',
          isError: true,
        );
        return;
      }

      // Skip route optimization only if in edit mode AND no changes were made in Step 1 and Step 2
      if (isEditing && !didStep1ParametersChange() && !didSelectedJobsChange()) {
        currentStep.value = 2;
        return;
      }

      // Optimize sequence and plan route using dev.loginetra and Ola APIs
      await optimizeAndPlanRoute();
      currentStep.value = 2;
    } else if (currentStep.value == 2) {
      await savePlanning();
    }
  }

  void toggleJobSelection(String jobId) {
    if (selectedJobIds.contains(jobId)) {
      selectedJobIds.remove(jobId);
    } else {
      selectedJobIds.add(jobId);
    }
    recalculateTotals();
  }

  void recalculateTotals() {
    double weight = 0.0;
    double volume = 0.0;
    for (var job in plannedJobs) {
      weight += job.totalWeight;
      volume += job.totalVolume;
    }
    totalWeight.value = weight;
    totalVolume.value = volume;
  }

  void previousStep() {
    if (currentStep.value > 0) {
      currentStep.value--;
    }
  }

  void goToStep(int step) {
    if (step == 0) {
      currentStep.value = 0;
    } else if (step == 1) {
      if (selectedSource.value != null && selectedDestination.value != null && selectedVehicleTypeId.value != null) {
        currentStep.value = 1;
      }
    } else if (step == 2) {
      if (selectedSource.value != null && selectedDestination.value != null && selectedVehicleTypeId.value != null && selectedJobIds.isNotEmpty) {
        currentStep.value = 2;
      }
    }
  }

  Future<void> savePlanning() async {
    if (!validateRouteOptions()) return;

    if (selectedJobIds.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please scan at least one job to plan.',
        isError: true,
      );
      return;
    }

    isSubmitting.value = true;
    try {
      final List<Map<String, dynamic>> segmentList = [];
      for (int i = 0; i < routeStopsList.length; i++) {
        final stop = routeStopsList[i];
        final List<String> loadCns = stop.loadCNs == '-' || stop.loadCNs.trim().isEmpty
            ? []
            : stop.loadCNs.split(',').map((e) => e.trim()).toList();
        final List<String> unloadCns = stop.unloadCNs == '-' || stop.unloadCNs.trim().isEmpty
            ? []
            : stop.unloadCNs.split(',').map((e) => e.trim()).toList();

        segmentList.add({
          "sequence": i + 1,
          "location": stop.locationName,
          "lat": stop.latitude,
          "lng": stop.longitude,
          "pickupWeight": stop.loadWeight,
          "deliveryWeight": stop.unloadWeight,
          "distance": (stop.distanceKm * 1000.0).round(), // in meters
          "duration": stop.durationSeconds, // in seconds
          "loadCns": loadCns,
          "unloadCns": unloadCns,
          "balanceWeight": stop.balanceWeight,
        });
      }

      final body = {
        "transportMode": selectedTransportMode.value,
        "vehicleTypeId": selectedVehicleTypeId.value,
        "ownershipType": selectedOwnershipType.value,
        if (selectedVehicleId.value != null) "vehicleId": selectedVehicleId.value,
        if (selectedDriverId.value != null) "driverId": selectedDriverId.value,
        if (selectedOwnershipType.value == 'Own' && selectedTripSheetId.value != null)
          "tripSheetId": selectedTripSheetId.value,
        "loadStatus": "LOADED",
        "source": _cleanLocationName(selectedSource.value),
        "destination": _cleanLocationName(selectedDestination.value),
        "routeName": routeStopsList.map((stop) => stop.locationName).join(' -> '),
        "routeKm": totalRouteDistance.value,
        "routeEta": totalRouteDuration.value,
        "routeEtaSeconds": totalRouteDurationSeconds.value,
        "routeSegment": segmentList,
        "legBehavior": selectedLegBehaviours.toList(),
        "via": selectedVias.toList(),
        "jobIds": selectedJobIds.toList(),
        if (selectedTripPlanStartDate.value != null)
          "tripPlanStartDate": selectedTripPlanStartDate.value!.toUtc().toIso8601String(),
      };

      final response = await _repository.saveTripPlanning(
        body: body,
        isEditing: isEditing,
        editingTripId: editingTripId.value,
      );
      if (response != null && response['status']?.toLowerCase() == 'success') {
        Get.back();

        // Trigger list reload in the main TripPlanning screen
        if (Get.isRegistered<TripPlanningController>()) {
          Get.find<TripPlanningController>().fetchTrips(reset: true);
        }

        showCommonDialog(
          title: 'Success',
          message: response['message'] ?? 'Trip planned successfully',
          isError: false,
        );
      } else {
        final msg = response?['message'] ?? 'Failed to save planning';
        showCommonDialog(title: 'Error', message: msg, isError: true);
      }
    } catch (e) {
      debugPrint('savePlanning error: $e');
      showCommonDialog(title: 'Error', message: e.toString(), isError: true);
    } finally {
      isSubmitting.value = false;
    }
  }



  /// Checks if the current planning contains only Pickup and Delivery jobs
  bool _isOnlyPickupAndDeliveryJobs() {
    if (plannedJobs.isEmpty) return false;
    return plannedJobs.every((job) {
      final behavior = (job.legBehavior ?? job.jobType ?? '').toString().toLowerCase().trim();
      if (behavior.isEmpty) {
        return selectedLegBehaviours.isNotEmpty &&
            selectedLegBehaviours.every((b) {
              final lb = b.toLowerCase().trim();
              return lb.contains('pickup') && lb.contains('delivery');
            });
      }
      return behavior.contains('pickup') && behavior.contains('delivery');
    });
  }

  /// Resolves the Pickup Origin ('From') location label for a job based on logistics behavior:
  /// - Delivery: Source Hub (S) or Via Hub (V). If job.from is in selectedVias, use that Via; otherwise default to Source Hub.
  /// - Linehaul: Source Hub (S) or Via Hub (V). If job.from is in selectedVias, use that Via; otherwise default to Source Hub.
  /// - Pickup / Pickup & Delivery: Source Location Address / Consignor Address (Client Pickup Location), or job.from, or Source Hub.
  String _getJobFromLocation(TripBookingJob job, String cleanSrcName) {
    final behavior = (job.legBehavior ?? '').toString().toLowerCase().trim();
    final srcAddr = (job.sourceLocationAddress != null && job.sourceLocationAddress!.trim().isNotEmpty)
        ? job.sourceLocationAddress!.trim()
        : (job.consignorAddress ?? '').trim();
    final fromLoc = (job.from ?? '').trim();
    final cleanFrom = _cleanLocationName(fromLoc).toLowerCase();
    final isViaFrom = selectedVias.any((v) {
      final cv = _cleanLocationName(v).toLowerCase();
      return cv.isNotEmpty && (cv == cleanFrom || cleanFrom.contains(cv) || cv.contains(cleanFrom));
    });

    // 1. Delivery job: Origin MUST be Source (S) or Via (V)
    if (behavior.contains('delivery') && !behavior.contains('pickup')) {
      if (isViaFrom && fromLoc.isNotEmpty) return fromLoc;
      return cleanSrcName;
    }

    // 2. Linehaul job: Origin MUST be Source (S) or Via (V)
    if (behavior.contains('linehaul')) {
      if (isViaFrom && fromLoc.isNotEmpty) return fromLoc;
      return cleanSrcName;
    }

    // 3. Pickup / Pickup & Delivery job: Origin is Source Location Address / Consignor Address (Client Pickup Location)
    if (srcAddr.isNotEmpty) return srcAddr;
    if (isViaFrom && fromLoc.isNotEmpty) return fromLoc;
    if (fromLoc.isNotEmpty) return fromLoc;
    return cleanSrcName;
  }

  /// Resolves the Delivery Destination ('To') location label for a job based on logistics behavior:
  /// - Delivery / Pickup & Delivery: Destination Location Address / Consignee Address (Client Delivery Location), or job.to, or Destination Hub.
  /// - Linehaul / Pickup: Destination Hub (D) or Via Hub (V). If job.to is in selectedVias, use that Via; otherwise default to Destination Hub.
  String _getJobToLocation(TripBookingJob job, String cleanDestName) {
    final behavior = (job.legBehavior ?? '').toString().toLowerCase().trim();
    final destAddr = (job.destinationLocationAddress != null && job.destinationLocationAddress!.trim().isNotEmpty)
        ? job.destinationLocationAddress!.trim()
        : (job.consigneeAddress ?? '').trim();
    final toLoc = (job.to ?? '').trim();
    final cleanTo = _cleanLocationName(toLoc).toLowerCase();
    final isViaTo = selectedVias.any((v) {
      final cv = _cleanLocationName(v).toLowerCase();
      return cv.isNotEmpty && (cv == cleanTo || cleanTo.contains(cv) || cv.contains(cleanTo));
    });

    // 1. Delivery / Pickup & Delivery job: Destination is Destination Location Address / Consignee Address (Client Delivery Location)
    if (behavior.contains('delivery')) {
      if (destAddr.isNotEmpty) return destAddr;
      if (isViaTo && toLoc.isNotEmpty) return toLoc;
      if (toLoc.isNotEmpty) return toLoc;
      return cleanDestName;
    }

    // 2. Linehaul or Pickup job: Destination MUST be Destination Hub (D) or Via Hub (V)
    if (isViaTo && toLoc.isNotEmpty) return toLoc;
    return cleanDestName;
  }

  /// Checks if a job is loaded at the Start Branch (S)
  bool _isJobLoadedAtStartBranch(TripBookingJob job, String cleanSrcName) {
    final fromLoc = _cleanLocationName(_getJobFromLocation(job, cleanSrcName)).toLowerCase().trim();
    final srcName = cleanSrcName.toLowerCase().trim();
    return fromLoc == srcName;
  }

  /// Checks if a job is unloaded at the End Branch (D)
  bool _isJobUnloadedAtEndBranch(TripBookingJob job, String cleanDestName) {
    final toLoc = _cleanLocationName(_getJobToLocation(job, cleanDestName)).toLowerCase().trim();
    final destName = cleanDestName.toLowerCase().trim();
    return toLoc == destName;
  }

  /// Resolves coordinates for a location with fallbacks to avoid dropping any waypoint
  Map<String, double> _resolveLocationCoordinates(
    String locationName,
    double? preferredLat,
    double? preferredLng,
  ) {
    if (preferredLat != null && preferredLng != null && preferredLat != 0.0 && preferredLng != 0.0) {
      return {'lat': preferredLat, 'lng': preferredLng};
    }
    final clean = _cleanLocationName(locationName);
    final rawCoords = _getCoordinates(clean, rawRouteLocations);
    if (rawCoords != null) return rawCoords;

    final locCoords = _getCoordinates(clean, locationList) ?? _getCoordinates(locationName, locationList);
    if (locCoords != null) return locCoords;

    // Failsafe: lookup source coords or default static coords so point is NEVER dropped
    final srcCoords = _getCoordinates(_cleanLocationName(selectedSource.value), rawRouteLocations);
    if (srcCoords != null) {
      return {'lat': srcCoords['lat']!, 'lng': srcCoords['lng']!};
    }
    return {'lat': 28.4595, 'lng': 77.0266}; // default hub
  }

  /// Builds intermediate route locations from planned jobs
  List<Map<String, dynamic>> _buildMergedRouteLocationsFromJobs() {
    final cleanSrcName = _cleanLocationName(selectedSource.value);
    final cleanDestName = _cleanLocationName(selectedDestination.value);
    final Map<String, Map<String, dynamic>> grouped = {};

    void addPoint({
      required String locationName,
      required double lat,
      required double lng,
      required double pickupWt,
      required double deliveryWt,
      required List<String> loadCns,
      required List<String> unloadCns,
    }) {
      final key = _cleanLocationName(locationName).toLowerCase().trim();
      if (key.isEmpty) return;

      if (grouped.containsKey(key)) {
        final existing = grouped[key]!;
        existing['pickupWeight'] = (existing['pickupWeight'] as double) + pickupWt;
        existing['deliveryWeight'] = (existing['deliveryWeight'] as double) + deliveryWt;
        final existingLoad = List<String>.from(existing['loadCns'] ?? []);
        final existingUnload = List<String>.from(existing['unloadCns'] ?? []);
        existing['loadCns'] = {...existingLoad, ...loadCns}.toList();
        existing['unloadCns'] = {...existingUnload, ...unloadCns}.toList();
      } else {
        grouped[key] = {
          'locationName': locationName,
          'lat': lat,
          'lng': lng,
          'pickupWeight': pickupWt,
          'deliveryWeight': deliveryWt,
          'loadCns': loadCns.toSet().toList(),
          'unloadCns': unloadCns.toSet().toList(),
        };
      }
    }

    for (var job in plannedJobs) {
      final cn = job.gcNumber;
      final cnList = (cn != null && cn.trim().isNotEmpty) ? [cn.trim()] : <String>[];
      final fromLoc = _getJobFromLocation(job, cleanSrcName);
      final toLoc = _getJobToLocation(job, cleanDestName);

      // 1. Intermediate Pickup Stop
      // If From location is NOT Start Branch, it must be picked up at an intermediate stop!
      if (!_isJobLoadedAtStartBranch(job, cleanSrcName)) {
        final double? lat = job.sourceLatitude ?? job.consignorLatitude;
        final double? lng = job.sourceLongitude ?? job.consignorLongitude;
        final coords = _resolveLocationCoordinates(fromLoc, lat, lng);
        addPoint(
          locationName: fromLoc,
          lat: coords['lat']!,
          lng: coords['lng']!,
          pickupWt: job.totalWeight,
          deliveryWt: 0.0,
          loadCns: cnList,
          unloadCns: [],
        );
      }

      // 2. Intermediate Delivery Stop
      // If job has delivery behavior (or pickup and delivery) and To location is NOT End Branch,
      // it must be delivered at an intermediate stop!
      final behavior = (job.legBehavior ?? '').toString().toLowerCase().trim();
      final hasDelivery = behavior.contains('delivery');
      if (hasDelivery && !_isJobUnloadedAtEndBranch(job, cleanDestName)) {
        final double? lat = job.destinationLatitude ?? job.consigneeLatitude;
        final double? lng = job.destinationLongitude ?? job.consigneeLongitude;
        final coords = _resolveLocationCoordinates(toLoc, lat, lng);
        addPoint(
          locationName: toLoc,
          lat: coords['lat']!,
          lng: coords['lng']!,
          pickupWt: 0.0,
          deliveryWt: job.totalWeight,
          loadCns: [],
          unloadCns: cnList,
        );
      }
    }

    return grouped.values.toList();
  }

  bool _validateRouteSequence(List<Map<String, dynamic>> path) {
    return _getSequenceValidationError(path) == null;
  }

  String? _getSequenceValidationError(List<Map<String, dynamic>> path) {
    double runningBalance = 0;
    final Set<String> loadedCns = {};

    for (var segment in path) {
      final stopName = segment['locationName'] ?? 'Stop';
      final List<String> segmentLoadCns = List<String>.from(segment['loadCns'] ?? []);
      final List<String> segmentUnloadCns = List<String>.from(segment['unloadCns'] ?? []);

      for (var cn in segmentLoadCns) {
        loadedCns.add(cn);
      }

      for (var cn in segmentUnloadCns) {
        if (!loadedCns.contains(cn)) {
          return 'Cannot unload CN $cn at $stopName before loading it first.';
        }
      }

      runningBalance += (segment['pickupWeight'] as double? ?? 0.0) - (segment['deliveryWeight'] as double? ?? 0.0);
      if (runningBalance < 0) {
        return 'Weight balance drops below zero (${runningBalance.toStringAsFixed(3)} Ton) after stop $stopName.';
      }
    }
    return null;
  }

  List<Map<String, dynamic>>? _buildDefaultSequencedPath(
      Map<String, dynamic> startPoint,
      List<Map<String, dynamic>> middlePoints,
      Map<String, dynamic> endPoint,
      ) {
    final List<Map<String, dynamic>> pending = List<Map<String, dynamic>>.from(middlePoints);
    final List<Map<String, dynamic>> ordered = [startPoint];
    final Set<String> loadedCns = Set<String>.from(startPoint['loadCns'] ?? []);
    double runningBalance = (startPoint['pickupWeight'] as double? ?? 0.0) - (startPoint['deliveryWeight'] as double? ?? 0.0);

    while (pending.isNotEmpty) {
      final List<int> validCandidateIndexes = [];

      for (int i = 0; i < pending.length; i++) {
        final point = pending[i];
        final List<String> unloadCns = List<String>.from(point['unloadCns'] ?? []);

        bool cnsLoaded = true;
        for (var cn in unloadCns) {
          if (!loadedCns.contains(cn)) {
            cnsLoaded = false;
            break;
          }
        }
        if (!cnsLoaded) continue;

        final double projectedBalance = runningBalance + (point['pickupWeight'] as double? ?? 0.0) - (point['deliveryWeight'] as double? ?? 0.0);
        if (projectedBalance >= 0) {
          validCandidateIndexes.add(i);
        }
      }

      if (validCandidateIndexes.isEmpty) {
        return null;
      }

      int bestIndex = validCandidateIndexes[0];
      for (var candidateIndex in validCandidateIndexes) {
        final selected = pending[bestIndex];
        final candidate = pending[candidateIndex];

        final double selectedProjected = runningBalance + (selected['pickupWeight'] as double? ?? 0.0) - (selected['deliveryWeight'] as double? ?? 0.0);
        final double candidateProjected = runningBalance + (candidate['pickupWeight'] as double? ?? 0.0) - (candidate['deliveryWeight'] as double? ?? 0.0);

        if (candidateProjected > selectedProjected) {
          bestIndex = candidateIndex;
        }
      }

      final chosen = pending.removeAt(bestIndex);
      final List<String> chosenLoadCns = List<String>.from(chosen['loadCns'] ?? []);
      for (var cn in chosenLoadCns) {
        loadedCns.add(cn);
      }
      runningBalance += (chosen['pickupWeight'] as double? ?? 0.0) - (chosen['deliveryWeight'] as double? ?? 0.0);
      ordered.add(chosen);
    }

    ordered.add(endPoint);
    final finalValidation = _validateRouteSequence(ordered);
    return finalValidation ? ordered : null;
  }

  Future<void> reorderStops(int oldIndex, int newIndex) async {
    final lastIndex = routeStopsList.length - 1;
    if (oldIndex == 0 || oldIndex == lastIndex || newIndex == 0 || newIndex > lastIndex) {
      Get.snackbar(
        'Warning',
        'Source and Destination cannot be reordered.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orangeAccent,
        colorText: Colors.white,
      );
      return;
    }

    // Reorder routeStopsList internally first to run validation
    final List<RoutePlanningStop> reorderedStops = List.from(routeStopsList);

    // Adjust newIndex if moving downwards
    int adjustedNewIndex = newIndex;
    if (adjustedNewIndex > oldIndex) {
      adjustedNewIndex -= 1;
    }

    final moved = reorderedStops.removeAt(oldIndex);
    reorderedStops.insert(adjustedNewIndex, moved);

    // Map RoutePlanningStop back to validation format
    final List<Map<String, dynamic>> pathPoints = reorderedStops.map((stop) => {
      'locationName': stop.locationName,
      'lat': stop.latitude,
      'lng': stop.longitude,
      'pickupWeight': stop.loadWeight,
      'deliveryWeight': stop.unloadWeight,
      'loadCns': stop.loadCNs == '-' ? <String>[] : stop.loadCNs.split(', '),
      'unloadCns': stop.unloadCNs == '-' ? <String>[] : stop.unloadCNs.split(', '),
    }).toList();

    // Run sequence validation
    final String? validationError = _getSequenceValidationError(pathPoints);
    if (validationError != null) {
      Get.snackbar(
        'Invalid Sequence',
        validationError,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
      return;
    }

    isLoading.value = true;
    try {
      // Re-calculate the balance weights based on the new sequence
      double currentWeight = 0.0;
      double maxWeight = 0.0;
      final List<RoutePlanningStop> updatedStops = [];

      for (int i = 0; i < reorderedStops.length; i++) {
        final stop = reorderedStops[i];
        currentWeight += stop.loadWeight - stop.unloadWeight;
        if (currentWeight > maxWeight) {
          maxWeight = currentWeight;
        }
        updatedStops.add(RoutePlanningStop(
          locationName: stop.locationName,
          eta: stop.eta,
          loadWeight: stop.loadWeight,
          loadCNs: stop.loadCNs,
          unloadWeight: stop.unloadWeight,
          unloadCNs: stop.unloadCNs,
          balanceWeight: currentWeight,
          isBranch: stop.isBranch,
          latitude: stop.latitude,
          longitude: stop.longitude,
        ));
      }

      // Build intermediate waypoints string for Ola Maps Directions API
      final List<String> waypointStrings = [];
      for (int i = 1; i < updatedStops.length - 1; i++) {
        waypointStrings.add('${updatedStops[i].latitude},${updatedStops[i].longitude}');
      }
      final String waypointsParam = waypointStrings.join('|');

      final String origin = '${updatedStops[0].latitude},${updatedStops[0].longitude}';
      final String destination = '${updatedStops.last.latitude},${updatedStops.last.longitude}';

      final olaRes = await _repository.fetchOlaDirections(
        origin: origin,
        destination: destination,
        waypointsParam: waypointsParam,
      );

      List legs = [];
      bool useFallbackDirections = false;
      String? encodedPolyline;

      final olaStatus = olaRes?['status']?.toString().toUpperCase();
      if (olaRes == null || olaStatus != 'SUCCESS' || (olaRes['routes'] as List).isEmpty) {
        useFallbackDirections = true;
      } else {
        final route = olaRes['routes'][0];
        legs = route['legs'] ?? [];
        final rawPoly = route['overview_polyline'] ?? route['overviewPolyline'] ?? route['polyline'];
        if (rawPoly is Map) {
          encodedPolyline = rawPoly['points']?.toString();
        } else if (rawPoly is String) {
          encodedPolyline = rawPoly;
        }
      }

      double totalDistance = 0.0;
      int totalDurationSeconds = 0;
      final List<RoutePlanningStop> finalStopsList = [];

      for (int i = 0; i < updatedStops.length; i++) {
        final stop = updatedStops[i];
        String eta = '- (0)';
        double distKm = 0.0;
        int durSec = 0;

        if (!useFallbackDirections && i < legs.length) {
          final leg = legs[i];
          distKm = _parseDistance(leg['distance']) / 1000.0;
          durSec = _parseDuration(leg['duration']);
        } else {
          if (i < updatedStops.length - 1) {
            final nextPt = updatedStops[i + 1];
            distKm = _calculateDistance(
              stop.latitude,
              stop.longitude,
              nextPt.latitude,
              nextPt.longitude,
            );
            // Smart average speed: 30 km/h for short city routes, 60 km/h for long highway trips
            final double avgSpeed = distKm < 50.0 ? 30.0 : 60.0;
            durSec = (distKm / avgSpeed * 3600.0).round();
          }
        }

        totalDistance += distKm;
        totalDurationSeconds += durSec;

        if (i < updatedStops.length - 1) {
          eta = '${_formatDuration(durSec)} (${distKm.toStringAsFixed(2)})';
        } else {
          eta = '-';
        }

        finalStopsList.add(RoutePlanningStop(
          locationName: stop.locationName,
          eta: eta,
          distanceKm: distKm,
          durationSeconds: durSec,
          loadWeight: stop.loadWeight,
          loadCNs: stop.loadCNs,
          unloadWeight: stop.unloadWeight,
          unloadCNs: stop.unloadCNs,
          balanceWeight: stop.balanceWeight,
          isBranch: stop.isBranch,
          latitude: stop.latitude,
          longitude: stop.longitude,
        ));
      }

      routeStopsList.assignAll(finalStopsList);
      totalRouteDistance.value = totalDistance;
      totalRouteDuration.value = _formatDuration(totalDurationSeconds);
      totalRouteDurationSeconds.value = totalDurationSeconds; // <--- ADD THIS LINE
      peakLoadWeight.value = maxWeight;

      if (!useFallbackDirections && encodedPolyline != null && encodedPolyline.trim().isNotEmpty) {
        polylinePoints.assignAll(_decodePolyline(encodedPolyline.trim()));
      } else {
        polylinePoints.assignAll(finalStopsList.map((s) => LatLng(s.latitude, s.longitude)));
      }

      Get.snackbar(
        'Success',
        'Stops sequence updated successfully.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('reorderStops error: $e');
      showCommonDialog(
        title: 'Reordering Error',
        message: 'Could not update stops sequence: $e',
        isError: true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Ensures polylinePoints are loaded if the route map is opened and they are empty.
  Future<void> fetchRoutePolylineIfEmpty() async {
    if (polylinePoints.isNotEmpty || routeStopsList.length < 2) return;
    try {
      final origin = '${routeStopsList.first.latitude},${routeStopsList.first.longitude}';
      final destination = '${routeStopsList.last.latitude},${routeStopsList.last.longitude}';
      final List<String> waypointStrings = [];
      for (int i = 1; i < routeStopsList.length - 1; i++) {
        waypointStrings.add('${routeStopsList[i].latitude},${routeStopsList[i].longitude}');
      }
      final waypointsParam = waypointStrings.join('|');

      final olaRes = await _repository.fetchOlaDirections(
        origin: origin,
        destination: destination,
        waypointsParam: waypointsParam,
      );

      final olaStatus = olaRes?['status']?.toString().toUpperCase();
      if (olaRes != null && olaStatus == 'SUCCESS' && (olaRes['routes'] as List).isNotEmpty) {
        final route = olaRes['routes'][0];
        final rawPoly = route['overview_polyline'] ?? route['overviewPolyline'] ?? route['polyline'];
        String? encoded;
        if (rawPoly is Map) {
          encoded = rawPoly['points']?.toString();
        } else if (rawPoly is String) {
          encoded = rawPoly;
        }
        if (encoded != null && encoded.trim().isNotEmpty) {
          polylinePoints.assignAll(_decodePolyline(encoded.trim()));
        }
      }
    } catch (e) {
      debugPrint("fetchRoutePolylineIfEmpty error: $e");
    }
  }
}
