import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import '../models/tripPlanningModels.dart';
import '../models/resource_allocation_models.dart';
import '../controllers/tripPlanningController.dart';
import '../repositories/trip_planning_repository.dart';
import 'tabs/resource_allocation_basic_info_tab.dart';
import 'tabs/resource_allocation_handlers_tab.dart';
import 'tabs/resource_allocation_equipment_tab.dart';
import 'tabs/resource_allocation_vehicle_driver_tab.dart';
import 'package:transportation/features/operations/execution/tripExecution/repositories/trip_execution_detail_repository.dart';

typedef _HandlerDetail = HandlerDetail;
typedef _HandlerEntry = HandlerEntry;
typedef _EquipmentDetail = EquipmentDetail;
typedef _EquipmentEntry = EquipmentEntry;

class ResourceAllocationScreen extends StatefulWidget {
  const ResourceAllocationScreen({super.key});

  @override
  State<ResourceAllocationScreen> createState() => _ResourceAllocationScreenState();
}

class _ResourceAllocationScreenState extends State<ResourceAllocationScreen> {
  late final TripPlanningRecord trip;
  final TripPlanningRepository _repository = Get.isRegistered<TripPlanningRepository>()
      ? Get.find<TripPlanningRepository>()
      : Get.put(TripPlanningRepository());
  bool _isLoadingVendors = false;
  List<dynamic> _vendors = [];
  List<String> _routeLocations = [];

  List<String> _extractLocationsFromTrip(TripPlanningRecord trip) {

    final List<String> locs = [];
    if (trip.source.trim().isNotEmpty) {
      locs.add(trip.source.trim());
    }
    for (final job in trip.bookingJobs) {
      final loc = (job.jobLocation != null && job.jobLocation!.trim().isNotEmpty)
          ? job.jobLocation!.trim()
          : ((job.sourceLocationAddress != null && job.sourceLocationAddress!.trim().isNotEmpty)
              ? job.sourceLocationAddress!.trim()
              : ((job.consignorAddress != null && job.consignorAddress!.trim().isNotEmpty)
                  ? job.consignorAddress!.trim()
                  : ((job.from != null && job.from!.trim().isNotEmpty)
                      ? job.from!.trim()
                      : '')));
      if (loc.isNotEmpty && !locs.contains(loc)) locs.add(loc);

      final destLoc = (job.destinationLocationAddress != null && job.destinationLocationAddress!.trim().isNotEmpty)
          ? job.destinationLocationAddress!.trim()
          : ((job.consigneeAddress != null && job.consigneeAddress!.trim().isNotEmpty)
              ? job.consigneeAddress!.trim()
              : ((job.to != null && job.to!.trim().isNotEmpty)
                  ? job.to!.trim()
                  : ''));
      if (destLoc.isNotEmpty && !locs.contains(destLoc)) locs.add(destLoc);
    }
    if (trip.via != null && trip.via!.trim().isNotEmpty && !locs.contains(trip.via!.trim())) {
      locs.add(trip.via!.trim());
    }
    if (trip.destination.trim().isNotEmpty && !locs.contains(trip.destination.trim())) {
      locs.add(trip.destination.trim());
    }
    return locs.where((l) => l.trim().isNotEmpty).toList();
  }

  Future<void> _fetchRouteLocations() async {
    final initialLocs = _extractLocationsFromTrip(trip);
    if (initialLocs.isNotEmpty && mounted) {
      setState(() {
        _routeLocations = initialLocs;
      });
    }

    if (trip.id.isEmpty) return;
    try {
      final repo = TripExecutionDetailRepository();
      final detail = await repo.fetchTripDetails(trip.id);
      if (detail != null && detail.routeSegments.isNotEmpty) {
        final List<String> segLocs = [];
        for (final seg in detail.routeSegments) {
          final l = seg.location.trim();
          if (l.isNotEmpty && !segLocs.contains(l)) {
            segLocs.add(l);
          }
        }
        if (segLocs.isNotEmpty && mounted) {
          setState(() {
            _routeLocations = segLocs;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching route segments for locations: $e');
    }
  }
  
  // Selected ownership type for each tab
  String? _selectedVehicleDriverOwnership;
  String? _selectedHandlersOwnership;
  String? _selectedEquipmentOwnership;

  // Dedicated ownership type state variables
  String? _selectedVehicleId;
  Map<String, dynamic>? _selectedVehicleData;
  String? _selectedVehicleVendorId;
  Map<String, dynamic>? _selectedVehicleVendorData;
  String? _selectedVehicleDriverId;
  Map<String, dynamic>? _selectedVehicleDriverData;

  // Own ownership type state variables
  String? _selectedOwnTripSheetId;
  String? _selectedOwnVehicleId;
  Map<String, dynamic>? _selectedOwnVehicleData;
  String? _selectedOwnDriverId;
  Map<String, dynamic>? _selectedOwnDriverData;

  // Handlers tab state variables
  String? _selectedHandlersVendorId;
  Map<String, dynamic>? _selectedHandlersVendorData;
  DateTime? _selectedHandlersLastResponseDate;
  final TextEditingController _handlersRemarksController = TextEditingController();
  final List<_HandlerEntry> _handlerEntries = [];
  List<dynamic> _handlerVendors = [];
  bool _isLoadingHandlerVendors = false;

  // Equipment tab state variables
  DateTime? _selectedEquipmentLastResponseDate;
  final TextEditingController _equipmentRemarksController = TextEditingController();
  final List<_EquipmentEntry> _equipmentEntries = [];
  List<dynamic> _equipmentVendors = [];
  bool _isLoadingEquipmentVendors = false;
  String? _selectedEquipmentVendorId;
  Map<String, dynamic>? _selectedEquipmentVendorData;
  bool _showEquipmentVendorValidationError = false;

  // Last Response Date & Remarks for Vehicle Driver tab
  DateTime? _selectedLastResponseDate;
  final TextEditingController _remarksController = TextEditingController();
  final TextEditingController _askingPriceController = TextEditingController();

  void _onSharedLastResponseDateChanged(DateTime? dt) {
    setState(() {
      _selectedLastResponseDate = dt;
      _selectedHandlersLastResponseDate = dt;
      _selectedEquipmentLastResponseDate = dt;
      _showLastResponseDateValidationError = false;
      _showHandlersLastResponseDateValidationError = false;
      _showEquipmentLastResponseDateValidationError = false;
    });
  }

  // Validation flags
  bool _showVehicleDriverValidationError = false;
  bool _showHandlersValidationError = false;
  bool _showEquipmentValidationError = false;
  bool _showLastResponseDateValidationError = false;
  bool _showAskingPriceValidationError = false;
  bool _showVehicleValidationError = false;
  bool _showVendorValidationError = false;
  bool _showOwnVehicleValidationError = false;
  bool _showOwnDriverValidationError = false;
  bool _showHandlersLastResponseDateValidationError = false;
  bool _showHandlersVendorValidationError = false;
  bool _showEquipmentLastResponseDateValidationError = false;

  int? _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '');
  }

  double? _toDouble(dynamic v) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '');
  }

  void _initializeFromTrip() {
    // 1. Vehicle Driver Autofill
    _selectedVehicleDriverOwnership = trip.ownershipType;
    if (_selectedVehicleDriverOwnership == 'Own') {
      _selectedOwnTripSheetId = trip.tripSheetId ?? trip.tripSheet?.id;
      if (trip.vehicle != null) {
        _selectedOwnVehicleId = trip.vehicleId;
        _selectedOwnVehicleData = {
          'id': trip.tripSheetId ?? trip.tripSheet?.id ?? trip.vehicleId,
          'tripSheetId': trip.tripSheetId ?? trip.tripSheet?.id,
          'vehicleId': trip.vehicleId,
          'vehicle': {
            'vehicleNumber': trip.vehicle!.vehicleNumber,
          },
          'vehicleNumber': trip.vehicle!.vehicleNumber,
        };
      }
      if (trip.driver != null) {
        _selectedOwnDriverId = trip.driverId;
        _selectedOwnDriverData = {
          'id': trip.driverId,
          'nameCode': trip.driver!.nameCode,
        };
      }
    } else if (_selectedVehicleDriverOwnership == 'Dedicated') {
      if (trip.vehicle != null) {
        _selectedVehicleId = trip.vehicleId;
        _selectedVehicleData = {
          'id': trip.vehicleId,
          'vehicleNumber': trip.vehicle!.vehicleNumber,
        };
      }
      if (trip.driver != null) {
        _selectedVehicleDriverId = trip.driverId;
        _selectedVehicleDriverData = {
          'id': trip.driverId,
          'nameCode': trip.driver!.nameCode,
        };
      }
      if (trip.vendor != null) {
        final vMap = trip.vendor as Map?;
        if (vMap != null) {
          _selectedVehicleVendorId = vMap['id']?.toString();
          _selectedVehicleVendorData = Map<String, dynamic>.from(vMap);
        }
      }
    } else if (_selectedVehicleDriverOwnership == 'Contracted' || _selectedVehicleDriverOwnership == 'Market') {
      final tripBid = trip.bid as Map?;
      if (tripBid != null) {
        _askingPriceController.text = tripBid['askingPrice']?.toString() ?? '';
        _remarksController.text = tripBid['remark']?.toString() ?? '';
        _selectedLastResponseDate = tripBid['lastResponseDate'] != null ? DateTime.tryParse(tripBid['lastResponseDate'].toString()) : null;
        final bidSups = tripBid['bidSuppliers'] as List?;
        if (bidSups != null) {
          _vendors = bidSups
              .map((bs) => bs['vendor'])
              .where((v) => v != null)
              .map((v) => Map<String, dynamic>.from(v as Map))
              .toList();
        }
      }
    }

    // 2. Handlers Autofill
    final tripHandler = trip.tripHandlers.firstOrNull;
    if (tripHandler != null) {
      _selectedHandlersOwnership = tripHandler.rawJson?['ownershipType']?.toString();
      if (_selectedHandlersOwnership == 'Dedicated') {
        final vendorMap = tripHandler.rawJson?['vendor'] as Map?;
        if (vendorMap != null) {
          _selectedHandlersVendorId = vendorMap['id']?.toString();
          _selectedHandlersVendorData = Map<String, dynamic>.from(vendorMap);
        }
      }
      final bidMap = tripHandler.rawJson?['bid'] as Map?;
      if (bidMap != null) {
        _handlersRemarksController.text = bidMap['remark']?.toString() ?? '';
        _selectedHandlersLastResponseDate = bidMap['lastResponseDate'] != null ? DateTime.tryParse(bidMap['lastResponseDate'].toString()) : null;
        final bidSups = bidMap['bidSuppliers'] as List?;
        if (bidSups != null) {
          _handlerVendors = bidSups
              .map((bs) => bs['vendor'])
              .where((v) => v != null)
              .map((v) => Map<String, dynamic>.from(v as Map))
              .toList();
        }
      }
      
      _handlerEntries.clear();
      for (var detail in tripHandler.details) {
        final rawDetail = detail.rawJson;
        if (rawDetail != null) {
          final entry = _HandlerEntry();
          entry.roleId = rawDetail['roleId']?.toString();
          entry.roleData = {
            'id': rawDetail['roleId']?.toString(),
            'roleName': detail.role?.roleName,
          };
          entry.count = _toInt(rawDetail['handlerCount']);
          entry.askingPrice = _toDouble(rawDetail['askingPrice']);
          entry.locationId = rawDetail['location']?.toString();
          entry.locationData = {
            'id': rawDetail['location']?.toString(),
            'branchName': rawDetail['location']?.toString(),
          };
          entry.timeFrom = rawDetail['timeFrom'] != null ? DateTime.tryParse(rawDetail['timeFrom'].toString()) : null;
          entry.timeTo = rawDetail['timeTo'] != null ? DateTime.tryParse(rawDetail['timeTo'].toString()) : null;
          
          final infoList = rawDetail['handlerInfo'] as List?;
          if (infoList != null) {
            entry.details = infoList.map((info) {
              final iMap = info as Map;
              final hd = _HandlerDetail();
              hd.employeeId = iMap['vendorEmployeeId']?.toString() ?? iMap['employeeId']?.toString();
              hd.employeeCode = iMap['empCode']?.toString();
              hd.contactNumber = iMap['employeeContact']?.toString();
              hd.employeeData = {
                'id': hd.employeeId,
                'nameCode': iMap['employeeName']?.toString(),
                'fullName': iMap['employeeName']?.toString(),
              };
              return hd;
            }).toList();
          }
          _handlerEntries.add(entry);
        }
      }
    }

    // 3. Equipment Autofill
    final tripEquip = trip.tripEquipments.firstOrNull;
    if (tripEquip != null) {
      _selectedEquipmentOwnership = tripEquip.rawJson?['ownershipType']?.toString();
      if (_selectedEquipmentOwnership == 'Dedicated') {
        final vendorMap = tripEquip.rawJson?['vendor'] as Map?;
        if (vendorMap != null) {
          _selectedEquipmentVendorId = vendorMap['id']?.toString();
          _selectedEquipmentVendorData = Map<String, dynamic>.from(vendorMap);
        }
      }
      final bidMap = tripEquip.rawJson?['bid'] as Map?;
      if (bidMap != null) {
        _equipmentRemarksController.text = bidMap['remark']?.toString() ?? '';
        _selectedEquipmentLastResponseDate = bidMap['lastResponseDate'] != null ? DateTime.tryParse(bidMap['lastResponseDate'].toString()) : null;
        final bidSups = bidMap['bidSuppliers'] as List?;
        if (bidSups != null) {
          _equipmentVendors = bidSups
              .map((bs) => bs['vendor'])
              .where((v) => v != null)
              .map((v) => Map<String, dynamic>.from(v as Map))
              .toList();
        }
      }
      
      _equipmentEntries.clear();
      for (var detail in tripEquip.details) {
        final rawDetail = detail.rawJson;
        if (rawDetail != null) {
          final entry = _EquipmentEntry();
          entry.itemId = rawDetail['equipmentId']?.toString();
          final equipMap = rawDetail['equipment'] as Map?;
          entry.itemData = equipMap != null ? Map<String, dynamic>.from(equipMap) : null;
          entry.itemCode = rawDetail['equipmentCode']?.toString() ?? equipMap?['itemId']?.toString();
          entry.quantity = _toInt(rawDetail['quantity']);
          entry.askingPrice = _toDouble(rawDetail['askingPrice']);
          entry.locationId = rawDetail['location']?.toString();
          entry.timeFrom = rawDetail['timeFrom'] != null ? DateTime.tryParse(rawDetail['timeFrom'].toString()) : null;
          entry.timeTo = rawDetail['timeTo'] != null ? DateTime.tryParse(rawDetail['timeTo'].toString()) : null;
          
          final infoList = rawDetail['equipmentInfo'] as List?;
          if (infoList != null) {
            entry.details = infoList.map((info) {
              final iMap = info as Map;
              final ed = _EquipmentDetail();
              ed.serialId = iMap['serialId']?.toString() ?? iMap['equipmentSrNo']?.toString();
              ed.serialNumber = iMap['equipmentSrNo']?.toString() ?? iMap['serialNo']?.toString();
              ed.operatorName = iMap['operatorName']?.toString();
              ed.operatorContact = iMap['operatorContact']?.toString();
              return ed;
            }).toList();
          }
          _equipmentEntries.add(entry);
        }
      }
    }

    final initialDate = _selectedLastResponseDate ??
        _selectedHandlersLastResponseDate ??
        _selectedEquipmentLastResponseDate;
    if (initialDate != null) {
      _selectedLastResponseDate = initialDate;
      _selectedHandlersLastResponseDate = initialDate;
      _selectedEquipmentLastResponseDate = initialDate;
    }
  }

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is TripPlanningRecord) {
      trip = args;
      _routeLocations = _extractLocationsFromTrip(trip);
      _initializeFromTrip();
      _fetchVendors();
      _fetchHandlerVendors();
      _fetchEquipmentVendors();
      _fetchRouteLocations();
    } else {
      // Fallback in case arguments are missing
      Get.back();
      Get.snackbar("Error", "No trip data provided");
    }
  }

  @override
  void dispose() {
    _remarksController.dispose();
    _askingPriceController.dispose();
    _handlersRemarksController.dispose();
    _equipmentRemarksController.dispose();
    super.dispose();
  }

  Future<void> _fetchVendors() async {
    setState(() {
      _isLoadingVendors = true;
    });

    try {
      final data = await _repository.fetchApprovedVendors(trip.branchId);
      setState(() {
        _vendors = data;
      });
    } catch (e) {
      debugPrint("Error fetching vendors: $e");
    } finally {
      setState(() {
        _isLoadingVendors = false;
      });
    }
  }

  Future<void> _fetchHandlerVendors() async {
    setState(() {
      _isLoadingHandlerVendors = true;
    });

    try {
      final data = await _repository.fetchApprovedVendors(trip.branchId);
      setState(() {
        _handlerVendors = data;
      });
    } catch (e) {
      debugPrint("Error fetching handler vendors: $e");
    } finally {
      setState(() {
        _isLoadingHandlerVendors = false;
      });
    }
  }

  Future<void> _fetchEquipmentVendors() async {
    setState(() {
      _isLoadingEquipmentVendors = true;
    });

    try {
      final data = await _repository.fetchApprovedVendors(trip.branchId);
      setState(() {
        _equipmentVendors = data;
      });
    } catch (e) {
      debugPrint("Error fetching equipment vendors: $e");
    } finally {
      setState(() {
        _isLoadingEquipmentVendors = false;
      });
    }
  }


  void _handleSubmit() async {
    // Validate current selections
    bool hasError = false;
    
    if (_selectedVehicleDriverOwnership == 'Contracted' && _selectedLastResponseDate == null) {
      setState(() {
        _showLastResponseDateValidationError = true;
      });
      hasError = true;
    }
    if (_selectedVehicleDriverOwnership == 'Market') {
      if (_askingPriceController.text.trim().isEmpty) {
        setState(() {
          _showAskingPriceValidationError = true;
        });
        hasError = true;
      }
      if (_selectedLastResponseDate == null) {
        setState(() {
          _showLastResponseDateValidationError = true;
        });
        hasError = true;
      }
    }
    if (_selectedVehicleDriverOwnership == 'Dedicated') {
      if (_selectedVehicleId == null) {
        setState(() {
          _showVehicleValidationError = true;
        });
        hasError = true;
      }
      if (_selectedVehicleVendorId == null) {
        setState(() {
          _showVendorValidationError = true;
        });
        hasError = true;
      }
    }
    if (_selectedVehicleDriverOwnership == 'Own') {
      if (_selectedOwnVehicleId == null) {
        setState(() {
          _showOwnVehicleValidationError = true;
        });
        hasError = true;
      }
      if (_selectedOwnDriverId == null) {
        setState(() {
          _showOwnDriverValidationError = true;
        });
        hasError = true;
      }
    }

    // Handlers validation
    if (_selectedHandlersOwnership == 'Contracted' || _selectedHandlersOwnership == 'Market') {
      if (_selectedHandlersLastResponseDate == null) {
        setState(() {
          _showHandlersLastResponseDateValidationError = true;
        });
        hasError = true;
      }
    }
    if (_selectedHandlersOwnership == 'Dedicated') {
      if (_selectedHandlersVendorId == null) {
        setState(() {
          _showHandlersVendorValidationError = true;
        });
        hasError = true;
      }
    }

    // Verify all handler entries have completed handler details
    if (_selectedHandlersOwnership == 'Own') {
      for (var entry in _handlerEntries) {
        final totalCount = entry.count ?? 0;
        final filledCount = entry.details.where((d) => d.employeeId != null).length;
        if (filledCount != totalCount) {
          hasError = true;
          Get.snackbar(
            "Details Required",
            "Please fill in all handler details under the Handlers list.",
            backgroundColor: Colors.redAccent,
            colorText: Colors.white,
          );
          break;
        }
      }
    }

    // Equipment validation
    if (_selectedEquipmentOwnership == 'Contracted' || _selectedEquipmentOwnership == 'Market') {
      if (_selectedEquipmentLastResponseDate == null) {
        setState(() {
          _showEquipmentLastResponseDateValidationError = true;
        });
        hasError = true;
      }
    }
    if (_selectedEquipmentOwnership == 'Dedicated' || _selectedEquipmentOwnership == 'Own') {
      if (_selectedEquipmentOwnership == 'Dedicated' && _selectedEquipmentVendorId == null) {
        setState(() {
          _showEquipmentVendorValidationError = true;
        });
        hasError = true;
      }

      // Verify all equipment entries have completed equipment details
      for (var entry in _equipmentEntries) {
        final totalCount = entry.quantity ?? 0;
        final filledCount = entry.details.where((d) => d.serialNumber != null).length;
        if (filledCount != totalCount) {
          hasError = true;
          Get.snackbar(
            "Details Required",
            "Please fill in all equipment details under the Equipment list.",
            backgroundColor: Colors.redAccent,
            colorText: Colors.white,
          );
          break;
        }
      }
    }

    if (hasError) {
      Get.snackbar(
        "Validation Error",
        "Please fill in all required fields before submitting.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    // Success flow - hit allocate-resource API
    Map<String, dynamic>? vehicleSuppliersPayload;

    if (_selectedVehicleDriverOwnership == 'Contracted' || _selectedVehicleDriverOwnership == 'Market') {
      vehicleSuppliersPayload = {
        "ownershipType": _selectedVehicleDriverOwnership,
        "askingPrice": double.tryParse(_askingPriceController.text) ?? 0.0,
        "remarks": _remarksController.text,
        "suppliers": _vendors.map((v) => {
          "vendorId": v['id'],
          "bidSupplierName": v['contactPerson'] ?? v['name'] ?? '',
          "bidSupplierEmail": v['email'],
          "bidSupplierPhone": v['mobile']
        }).toList(),
      };
    } else if (_selectedVehicleDriverOwnership == 'Dedicated') {
      vehicleSuppliersPayload = {
        "ownershipType": _selectedVehicleDriverOwnership,
        "vehicleId": _selectedVehicleId,
        "driverId": _selectedVehicleDriverId,
        "vendorId": _selectedVehicleVendorId,
      };
    }

    final Map<String, dynamic> handlersPayload = _selectedHandlersOwnership != null
        ? {
            "ownershipType": _selectedHandlersOwnership,
          }
        : {};

    if (_selectedHandlersOwnership == 'Contracted' || _selectedHandlersOwnership == 'Market') {
      handlersPayload.addAll({
        if (_selectedHandlersLastResponseDate != null)
          "lastResponseDate": _selectedHandlersLastResponseDate!.toUtc().toIso8601String(),
        "remarks": _handlersRemarksController.text,
        "suppliers": _handlerVendors.map((v) => {
          "vendorId": v['id'],
          "bidSupplierName": v['contactPerson'] ?? v['name'] ?? '',
          "bidSupplierEmail": v['email'] ?? '',
          "bidSupplierPhone": v['mobile'] ?? v['phoneNumber'] ?? v['phone'] ?? ''
        }).toList(),
      }); /*
        "suppliers": _vendors.map((v) => {
          "vendorId": v['id'],
          "bidSupplierName": v['contactPerson'] ?? v['name'] ?? '',
          "bidSupplierEmail": v['email'],
          "bidSupplierPhone": v['mobile'] ?? v['phoneNumber'] ?? v['phone'] ?? ''
        }).toList(),
      });
*/    } else if (_selectedHandlersOwnership == 'Dedicated') {
      handlersPayload.addAll({
        "vendorId": _selectedHandlersVendorId,
      });
    }

    if (_selectedHandlersOwnership != null) {
      handlersPayload["details"] = _handlerEntries.map((entry) {
        final Map<String, dynamic> detailMap = {
          "handlerCount": entry.count ?? 0,
          "roleId": entry.roleId,
          "askingPrice": entry.askingPrice ?? 0.0,
          "location": entry.locationId,
          "timeFrom": entry.timeFrom?.toUtc().toIso8601String(),
          "timeTo": entry.timeTo?.toUtc().toIso8601String(),
        };

        if (_selectedHandlersOwnership == 'Own') {
          detailMap["handlerInfo"] = entry.details.map((d) => {
            "employeeName": d.employeeData?['nameCode'] ?? d.employeeData?['fullName'] ?? '',
            "employeeContact": d.contactNumber ?? '',
            "empCode": d.employeeCode ?? '',
            "vendorEmployeeId": d.employeeId ?? '',
            "employeeId": d.employeeId ?? '',
          }).toList();
        }

        return detailMap;
      }).toList();
    }

    final Map<String, dynamic> equipmentsPayload = _selectedEquipmentOwnership != null
        ? {
            "ownershipType": _selectedEquipmentOwnership,
          }
        : {};

    if (_selectedEquipmentOwnership == 'Contracted' || _selectedEquipmentOwnership == 'Market') {
      equipmentsPayload.addAll({
        if (_selectedEquipmentLastResponseDate != null)
          "lastResponseDate": _selectedEquipmentLastResponseDate!.toUtc().toIso8601String(),
        "remarks": _equipmentRemarksController.text,
        "suppliers": _equipmentVendors.map((v) => {
          "vendorId": v['id'],
          "bidSupplierName": v['contactPerson'] ?? v['name'] ?? '',
          "bidSupplierEmail": v['email'],
          "bidSupplierPhone": v['mobile'] ?? v['phoneNumber'] ?? v['phone'] ?? ''
        }).toList(),
      });
    } else if (_selectedEquipmentOwnership == 'Dedicated') {
      equipmentsPayload.addAll({
        "vendorId": _selectedEquipmentVendorId,
      });
    }

    if (_selectedEquipmentOwnership != null) {
      equipmentsPayload["details"] = _equipmentEntries.map((entry) {
        final Map<String, dynamic> detailMap = {
          "equipmentId": entry.itemId,
          "equipmentCode": entry.itemCode,
          "quantity": entry.quantity ?? 0,
          "askingPrice": entry.askingPrice ?? 0.0,
          "location": entry.locationId,
          "timeFrom": entry.timeFrom?.toUtc().toIso8601String(),
          "timeTo": entry.timeTo?.toUtc().toIso8601String(),
        };

        if (_selectedEquipmentOwnership == 'Dedicated' || _selectedEquipmentOwnership == 'Own') {
          detailMap["equipmentInfo"] = entry.details.map((d) => {
            "operatorName": d.operatorName ?? '',
            "operatorContact": d.operatorContact ?? '',
            "equipmentSrNo": d.serialNumber ?? '',
            "serialNo": d.serialNumber ?? '',
            "serialId": d.serialId ?? '',
          }).toList();
        }

        return detailMap;
      }).toList();
    }

    final tripSheetId = _selectedOwnTripSheetId ??
        _selectedOwnVehicleData?['tripSheetId']?.toString() ??
        _selectedOwnVehicleData?['id']?.toString() ??
        trip.tripSheetId ??
        trip.tripSheet?.id;

    final payload = <String, dynamic>{
      "tripId": trip.id,
      if (_selectedVehicleDriverOwnership == 'Own' && tripSheetId != null && tripSheetId.isNotEmpty)
        "tripSheetId": tripSheetId,
      if ((_selectedLastResponseDate ?? _selectedHandlersLastResponseDate ?? _selectedEquipmentLastResponseDate) != null)
        "lastResponseDate": (_selectedLastResponseDate ?? _selectedHandlersLastResponseDate ?? _selectedEquipmentLastResponseDate)!.toUtc().toIso8601String(),
      if (handlersPayload.isNotEmpty) "handlers": handlersPayload,
      if (equipmentsPayload.isNotEmpty) "equipments": equipmentsPayload,
      if (vehicleSuppliersPayload != null)
        "vehicleSuppliers": vehicleSuppliersPayload,
    };

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final response = await _repository.submitResourceAllocation(
        tripId: trip.id,
        payload: payload,
      );

      if (mounted) {
        Navigator.pop(context); // Close loading dialog
      }

      final isSuccess = response != null &&
          (response['status'] == 'success' ||
              response['status'] == 200 ||
              response['statusCode'] == 200 ||
              response['success'] == true ||
              response['data'] != null ||
              response['id'] != null);

      if (isSuccess) {
        if (mounted) {
          Navigator.of(context).pop(true);
        }

        Get.snackbar(
          "Success",
          "Allocation updated successfully.",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Call search-trip API to refresh parent list via controller
        try {
          final tripPlanningController = Get.find<TripPlanningController>();
          tripPlanningController.refreshList();
        } catch (e) {
          debugPrint("Failed to refresh trip list: $e");
        }
      } else {
        final errorMsg = response?['message'] ?? 'Failed to submit resource allocation';
        Get.snackbar(
          "Error",
          errorMsg,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
      }
      debugPrint("Error submitting resource allocation: $e");
      Get.snackbar(
        "Error",
        "An unexpected error occurred: $e",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: Get.isDarkMode ? AppColors.black : Colors.grey.shade50,
        appBar: AppBar(
          toolbarHeight: 56.0,
          backgroundColor: theme.primaryColor,
          elevation: 2,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, size: 20, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: Text(
            'Resource Allocation : ${trip.tripNumber}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white.withValues(alpha: 0.7),
            indicatorColor: Colors.white,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: const [
              Tab(text: 'Basic Info'),
              Tab(text: 'Vehicle Driver'),
              Tab(text: 'Handlers'),
              Tab(text: 'Equipment'),
            ],
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: TabBarView(
                  children: [
                    ResourceAllocationBasicInfoTab(trip: trip),
                    ResourceAllocationVehicleDriverTab(
                      selectedOwnership: _selectedVehicleDriverOwnership,
                      onOwnershipChanged: (val) {
                        setState(() {
                          _selectedVehicleDriverOwnership = val;
                          _showVehicleDriverValidationError = false;
                        });
                      },
                      showOwnershipError: _showVehicleDriverValidationError,
                      askingPriceController: _askingPriceController,
                      showAskingPriceError: _showAskingPriceValidationError,
                      selectedLastResponseDate: _selectedLastResponseDate,
                      onLastResponseDateChanged: _onSharedLastResponseDateChanged,
                      showLastResponseDateError: _showLastResponseDateValidationError,
                      remarksController: _remarksController,
                      vendors: _vendors,
                      isLoadingVendors: _isLoadingVendors,
                      onFetchVendors: _fetchVendors,
                      onDeleteVendor: (index) {
                        setState(() {
                          _vendors.removeAt(index);
                        });
                      },
                      selectedVehicleId: _selectedVehicleId,
                      selectedVehicleData: _selectedVehicleData,
                      onVehicleSelected: (vehicle) {
                        if (vehicle != null) {
                          setState(() {
                            _selectedVehicleData = vehicle;
                            _selectedVehicleId = vehicle['id']?.toString();
                            _showVehicleValidationError = false;

                            final vendor = vehicle['vendor'];
                            if (vendor != null) {
                              _selectedVehicleVendorId = vendor['id']?.toString();
                              _selectedVehicleVendorData = vendor;
                              _showVendorValidationError = false;
                            } else {
                              _selectedVehicleVendorId = null;
                              _selectedVehicleVendorData = null;
                            }

                            final drivers = vehicle['drivers'] as List?;
                            if (drivers != null && drivers.isNotEmpty) {
                              final driver = drivers[0];
                              _selectedVehicleDriverId = driver['id']?.toString();
                              _selectedVehicleDriverData = driver;
                            } else {
                              _selectedVehicleDriverId = null;
                              _selectedVehicleDriverData = null;
                            }
                          });
                        } else {
                          setState(() {
                            _selectedVehicleId = null;
                            _selectedVehicleData = null;
                            _selectedVehicleVendorId = null;
                            _selectedVehicleVendorData = null;
                            _selectedVehicleDriverId = null;
                            _selectedVehicleDriverData = null;
                          });
                        }
                      },
                      showVehicleError: _showVehicleValidationError,
                      selectedVehicleVendorId: _selectedVehicleVendorId,
                      selectedVehicleVendorData: _selectedVehicleVendorData,
                      onVehicleVendorIdChanged: (val) {
                        setState(() {
                          _selectedVehicleVendorId = val;
                          _selectedVehicleVendorData = null;
                          _showVendorValidationError = false;
                        });
                      },
                      onVehicleVendorSelected: (vendor) {
                        setState(() {
                          _selectedVehicleVendorData = vendor;
                          _showVendorValidationError = false;
                        });
                      },
                      showVehicleVendorError: _showVendorValidationError,
                      selectedVehicleDriverId: _selectedVehicleDriverId,
                      selectedVehicleDriverData: _selectedVehicleDriverData,
                      onVehicleDriverIdChanged: (val) {
                        setState(() {
                          _selectedVehicleDriverId = val;
                          _selectedVehicleDriverData = null;
                        });
                      },
                      onVehicleDriverSelected: (driver) {
                        setState(() {
                          _selectedVehicleDriverData = driver;
                        });
                      },
                      selectedOwnVehicleId: _selectedOwnVehicleId,
                      selectedOwnVehicleData: _selectedOwnVehicleData,
                      onOwnVehicleSelected: (tripSheet) {
                        if (tripSheet != null) {
                          setState(() {
                            _selectedOwnVehicleData = tripSheet;
                            _selectedOwnTripSheetId = tripSheet['id']?.toString() ?? tripSheet['tripSheetId']?.toString();
                            _selectedOwnVehicleId = tripSheet['vehicleId']?.toString();
                            _showOwnVehicleValidationError = false;

                            final driver = tripSheet['driver'];
                            if (driver != null) {
                              _selectedOwnDriverId = tripSheet['driverId']?.toString();
                              _selectedOwnDriverData = {
                                'id': tripSheet['driverId'],
                                'nameCode': driver['nameCode'],
                              };
                              _showOwnDriverValidationError = false;
                            } else {
                              _selectedOwnDriverId = null;
                              _selectedOwnDriverData = null;
                            }
                          });
                        } else {
                          setState(() {
                            _selectedOwnTripSheetId = null;
                            _selectedOwnVehicleId = null;
                            _selectedOwnVehicleData = null;
                            _selectedOwnDriverId = null;
                            _selectedOwnDriverData = null;
                          });
                        }
                      },
                      showOwnVehicleError: _showOwnVehicleValidationError,
                      selectedOwnDriverId: _selectedOwnDriverId,
                      selectedOwnDriverData: _selectedOwnDriverData,
                      onOwnDriverIdChanged: (val) {
                        setState(() {
                          _selectedOwnDriverId = val;
                          _selectedOwnDriverData = null;
                          _showOwnDriverValidationError = false;
                        });
                      },
                      onOwnDriverSelected: (driver) {
                        setState(() {
                          _selectedOwnDriverData = driver;
                          _showOwnDriverValidationError = false;
                        });
                      },
                      showOwnDriverError: _showOwnDriverValidationError,
                    ),
                    ResourceAllocationHandlersTab(
                      trip: trip,
                      routeLocations: _routeLocations,
                      selectedOwnership: _selectedHandlersOwnership,
                      onOwnershipChanged: (val) {
                        setState(() {
                          _selectedHandlersOwnership = val;
                          _showHandlersValidationError = false;
                          _handlerEntries.clear();
                        });
                      },
                      showOwnershipError: _showHandlersValidationError,
                      selectedVendorId: _selectedHandlersVendorId,
                      selectedVendorData: _selectedHandlersVendorData,
                      onVendorIdChanged: (val) {
                        setState(() {
                          _selectedHandlersVendorId = val;
                          _selectedHandlersVendorData = null;
                          _showHandlersVendorValidationError = false;
                        });
                      },
                      onVendorSelected: (vendor) {
                        setState(() {
                          _selectedHandlersVendorData = vendor;
                          _showHandlersVendorValidationError = false;
                        });
                      },
                      showVendorError: _showHandlersVendorValidationError,
                      selectedLastResponseDate: _selectedHandlersLastResponseDate,
                      onLastResponseDateChanged: _onSharedLastResponseDateChanged,
                      showLastResponseDateError: _showHandlersLastResponseDateValidationError,
                      remarksController: _handlersRemarksController,
                      handlerEntries: _handlerEntries,
                      onEntriesChanged: () => setState(() {}),
                      vendors: _handlerVendors,
                      isLoadingVendors: _isLoadingHandlerVendors,
                      onFetchVendors: _fetchHandlerVendors,
                      onDeleteVendor: (index) {
                        setState(() {
                          _handlerVendors.removeAt(index);
                        });
                      },
                    ), /*
                      onEntriesChanged: () => setState(() {}),
                      vendors: _vendors,
                      isLoadingVendors: _isLoadingVendors,
                      onFetchVendors: _fetchVendors,
                      onDeleteVendor: (index) {
                        setState(() {
                          _vendors.removeAt(index);
                        });
                      },
                    ),
*/                    ResourceAllocationEquipmentTab(
                      trip: trip,
                      routeLocations: _routeLocations,
                      selectedOwnership: _selectedEquipmentOwnership,
                      onOwnershipChanged: (val) {
                        setState(() {
                          _selectedEquipmentOwnership = val;
                          _showEquipmentValidationError = false;
                          _showEquipmentLastResponseDateValidationError = false;
                          _equipmentEntries.clear();
                        });
                      },
                      showOwnershipError: _showEquipmentValidationError,
                      selectedVendorId: _selectedEquipmentVendorId,
                      selectedVendorData: _selectedEquipmentVendorData,
                      onVendorIdChanged: (val) {
                        setState(() {
                          _selectedEquipmentVendorId = val;
                          _selectedEquipmentVendorData = null;
                          _showEquipmentVendorValidationError = false;
                        });
                      },
                      onVendorSelected: (vendor) {
                        setState(() {
                          _selectedEquipmentVendorData = vendor;
                          _showEquipmentVendorValidationError = false;
                        });
                      },
                      showVendorError: _showEquipmentVendorValidationError,
                      selectedLastResponseDate: _selectedEquipmentLastResponseDate,
                      onLastResponseDateChanged: _onSharedLastResponseDateChanged,
                      showLastResponseDateError: _showEquipmentLastResponseDateValidationError,
                      remarksController: _equipmentRemarksController,
                      equipmentEntries: _equipmentEntries,
                      onEntriesChanged: () => setState(() {}),
                      equipmentVendors: _equipmentVendors,
                      isLoadingEquipmentVendors: _isLoadingEquipmentVendors,
                      onFetchEquipmentVendors: _fetchEquipmentVendors,
                      onDeleteEquipmentVendor: (index) {
                        setState(() {
                          _equipmentVendors.removeAt(index);
                        });
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              
              // Bottom Footer Bar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
                ),
                padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 12.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: theme.primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: Text(
                          'CLOSE',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: ElevatedButton(
                        onPressed: _handleSubmit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: const Text(
                          'SUBMIT',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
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

}
