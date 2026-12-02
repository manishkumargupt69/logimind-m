import 'package:intl/intl.dart';
import 'package:transportation/core/utils/formatting_utils.dart';

/// Strongly-typed Domain Model for Consignment Notes (CN / GC).
class CnModel {
  final String id;
  final String? gcNumber;
  final dynamic gcStatus;
  final dynamic gcType;
  final String? gcDate;
  final String? customerName;
  final String? customerRefNo;
  final String? consignorName;
  final String? consigneeName;
  final String? consignorAddress;
  final String? consigneeAddress;
  final String? pickupDate;
  final String? expectedDeliveryDate;
  final String? edd;
  final String? rdd;
  final String? createdAt;
  final String? createdBy;
  final String? remarks;
  final bool? needPickup;
  final bool? dropByConsignor;
  final dynamic totalPackages;
  final String? packageUom;
  final dynamic totalWeight;
  final dynamic loadWeight;
  final String? weightUom;
  final String? loadWeightUom;
  final dynamic totalVolume;
  final String? volumeUom;
  final dynamic totalDistance;

  // Relations
  final dynamic customer;
  final dynamic customerContract;
  final dynamic billingParty;
  final dynamic service;
  final dynamic subService;
  final dynamic riskType;
  final dynamic riskCover;
  final dynamic deliveryType;
  final dynamic loadType;
  final dynamic vehicleType;
  final dynamic bookingBranch;
  final dynamic servingBranch;
  final dynamic deliveryBranch;
  final dynamic consignor;
  final dynamic consignee;

  // Dynamic Lists
  final List<dynamic> charges;
  final List<dynamic> articles;
  final List<dynamic> shipmentDetails;
  final List<dynamic> invoices;
  final List<dynamic> instructions;

  /// Holds the complete original response map for fallback and 100% backward-compatibility.
  final Map<String, dynamic> rawJson;

  const CnModel({
    required this.id,
    this.gcNumber,
    this.gcStatus,
    this.gcType,
    this.gcDate,
    this.customerName,
    this.customerRefNo,
    this.consignorName,
    this.consigneeName,
    this.consignorAddress,
    this.consigneeAddress,
    this.pickupDate,
    this.expectedDeliveryDate,
    this.edd,
    this.rdd,
    this.createdAt,
    this.createdBy,
    this.remarks,
    this.needPickup,
    this.dropByConsignor,
    this.totalPackages,
    this.packageUom,
    this.totalWeight,
    this.loadWeight,
    this.weightUom,
    this.loadWeightUom,
    this.totalVolume,
    this.volumeUom,
    this.totalDistance,
    this.customer,
    this.customerContract,
    this.billingParty,
    this.service,
    this.subService,
    this.riskType,
    this.riskCover,
    this.deliveryType,
    this.loadType,
    this.vehicleType,
    this.bookingBranch,
    this.servingBranch,
    this.deliveryBranch,
    this.consignor,
    this.consignee,
    this.charges = const [],
    this.articles = const [],
    this.shipmentDetails = const [],
    this.invoices = const [],
    this.instructions = const [],
    this.rawJson = const {},
  });

  factory CnModel.fromJson(Map<String, dynamic> json) {
    // Normalize shipment details list
    List<dynamic> shipmentList = [];
    final rawShipment = json['shipmentDetails'];
    if (rawShipment is List) {
      shipmentList = rawShipment;
    } else if (rawShipment is Map) {
      shipmentList = [rawShipment];
    }

    return CnModel(
      id: FormattingUtils.s(json['id']),
      gcNumber: FormattingUtils.s(json['gcNumber']),
      gcStatus: json['gcStatus'],
      gcType: json['gcType'],
      gcDate: json['gcDate']?.toString(),
      customerName: json['customerName']?.toString(),
      customerRefNo: json['customerRefNo']?.toString(),
      consignorName: json['consignorName']?.toString(),
      consigneeName: json['consigneeName']?.toString(),
      consignorAddress: json['consignorAddress']?.toString(),
      consigneeAddress: json['consigneeAddress']?.toString(),
      pickupDate: (json['pickupDate'] ?? json['pickupDateTime'])?.toString(),
      expectedDeliveryDate: json['expectedDeliveryDate']?.toString(),
      edd: json['edd']?.toString(),
      rdd: json['rdd']?.toString(),
      createdAt: json['createdAt']?.toString(),
      createdBy: json['createdBy']?.toString(),
      remarks: json['remarks']?.toString(),
      needPickup: json['needPickup'] is bool ? json['needPickup'] as bool : null,
      dropByConsignor: json['dropByConsignor'] is bool ? json['dropByConsignor'] as bool : null,
      totalPackages: json['totalPackages'],
      packageUom: (json['packageUom'] ?? json['packagesUom'])?.toString(),
      totalWeight: json['totalWeight'],
      loadWeight: json['loadWeight'],
      weightUom: (json['weightUom'] ?? json['loadWeightUom'])?.toString(),
      loadWeightUom: json['loadWeightUom']?.toString(),
      totalVolume: json['totalVolume'],
      volumeUom: json['volumeUom']?.toString(),
      totalDistance: json['totalDistance'],
      customer: json['customer'],
      customerContract: json['customerContract'],
      billingParty: json['billingParty'],
      service: json['service'],
      subService: json['subService'],
      riskType: json['riskType'],
      riskCover: json['riskCover'],
      deliveryType: json['deliveryType'],
      loadType: json['loadType'],
      vehicleType: json['vehicleType'],
      bookingBranch: json['bookingBranch'],
      servingBranch: json['servingBranch'],
      deliveryBranch: json['deliveryBranch'],
      consignor: json['consignor'],
      consignee: json['consignee'],
      charges: (json['Charge'] is List) ? json['Charge'] as List : const [],
      articles: (json['articles'] is List) ? json['articles'] as List : const [],
      shipmentDetails: shipmentList,
      invoices: (json['invoice'] is List) ? json['invoice'] as List : const [],
      instructions: (json['instructions'] is List) ? json['instructions'] as List : const [],
      rawJson: json,
    );
  }

  // ==========================================
  // Domain Getters
  // ==========================================

  String get displayGcNumber {
    if (gcNumber != null && gcNumber!.trim().isNotEmpty) {
      return gcNumber!.trim();
    }
    return 'No CN';
  }

  String get displayCustomerName {
    if (customerName != null && customerName!.trim().isNotEmpty) {
      return customerName!.trim();
    }
    final mapCust = FormattingUtils.map(customer);
    if (mapCust != null) {
      final name = FormattingUtils.s(mapCust['name']).isNotEmpty
          ? FormattingUtils.s(mapCust['name'])
          : FormattingUtils.s(mapCust['nameCode']);
      if (name.isNotEmpty) return name;
    }
    return '—';
  }

  String get displayStatus {
    if (gcStatus is Map) {
      return FormattingUtils.s(FormattingUtils.map(gcStatus)?['codeValue']);
    }
    final s = FormattingUtils.s(gcStatus);
    return s.isNotEmpty ? s : 'DRAFT';
  }

  bool get isConfirmed => displayStatus.toUpperCase() == 'CONFIRMED';
  bool get isDraft => displayStatus.toUpperCase() == 'DRAFT';

  String get displayType {
    if (gcType is Map) {
      return FormattingUtils.s(FormattingUtils.map(gcType)?['codeValue']);
    }
    return FormattingUtils.s(gcType);
  }

  String get formattedDate => FormattingUtils.formatDateTime(gcDate);
  String get formattedPickupDate => FormattingUtils.formatDateTime(pickupDate);
  String get formattedEdd => FormattingUtils.formatDateTime(expectedDeliveryDate ?? edd);
  String get formattedRdd => FormattingUtils.formatDateTime(rdd);
  String get formattedCreatedAt => FormattingUtils.formatDateTime(createdAt);

  String get originBranchName {
    final mapBranch = FormattingUtils.map(servingBranch) ?? FormattingUtils.map(bookingBranch);
    if (mapBranch != null) {
      return FormattingUtils.s(mapBranch['branchName']).isNotEmpty
          ? FormattingUtils.s(mapBranch['branchName'])
          : FormattingUtils.s(mapBranch['nameCode']);
    }
    return rawJson['servingBranch'] is String ? rawJson['servingBranch'] as String : '';
  }

  String get deliveryBranchName {
    final mapBranch = FormattingUtils.map(deliveryBranch);
    if (mapBranch != null) {
      return FormattingUtils.s(mapBranch['branchName']).isNotEmpty
          ? FormattingUtils.s(mapBranch['branchName'])
          : FormattingUtils.s(mapBranch['nameCode']);
    }
    return rawJson['deliveryBranch'] is String ? rawJson['deliveryBranch'] as String : '';
  }

  String get routeText {
    final origin = originBranchName;
    final dest = deliveryBranchName;
    return [origin, dest].where((e) => e.isNotEmpty).join(' ➔ ');
  }

  num get numTotalPackages => FormattingUtils.asNum(totalPackages);

  String get packagesDisplay {
    final pkgs = numTotalPackages;
    final uom = FormattingUtils.s(packageUom);
    if (pkgs > 0) {
      return uom.isNotEmpty ? '$pkgs $uom' : '$pkgs';
    }
    return '0';
  }

  num get numTotalWeight => FormattingUtils.asNum(totalWeight ?? loadWeight);

  String get weightDisplay {
    final wt = numTotalWeight;
    final uom = FormattingUtils.s(weightUom ?? loadWeightUom);
    if (wt > 0) {
      final formatted = NumberFormat('#,##,###.##').format(wt);
      return uom.isNotEmpty ? '$formatted $uom' : formatted;
    }
    return '0';
  }

  num get numTotalVolume => FormattingUtils.asNum(totalVolume);

  String get volumeDisplay {
    final vol = numTotalVolume;
    final uom = FormattingUtils.s(volumeUom);
    if (vol > 0) {
      final formatted = NumberFormat('#,##,###.##').format(vol);
      return uom.isNotEmpty ? '$formatted $uom' : formatted;
    }
    return '0';
  }

  String get serviceDisplay {
    final mapSvc = FormattingUtils.map(service);
    if (mapSvc != null) {
      return FormattingUtils.s(mapSvc['serviceName']).isNotEmpty
          ? FormattingUtils.s(mapSvc['serviceName'])
          : FormattingUtils.s(mapSvc['nameCode']);
    }
    return FormattingUtils.s(service);
  }

  String get subServicesDisplay => FormattingUtils.subServicesText(subService);

  String get vehicleTypeDisplay {
    final mapVeh = FormattingUtils.map(vehicleType);
    if (mapVeh != null) {
      return FormattingUtils.s(mapVeh['vehicleType']).isNotEmpty
          ? FormattingUtils.s(mapVeh['vehicleType'])
          : FormattingUtils.s(mapVeh['nameCode']);
    }
    return FormattingUtils.s(vehicleType);
  }

  String get billingPartyDisplay {
    final mapParty = FormattingUtils.map(billingParty);
    if (mapParty != null) {
      return FormattingUtils.s(mapParty['nameCode']).isNotEmpty
          ? FormattingUtils.s(mapParty['nameCode'])
          : FormattingUtils.s(mapParty['name']);
    }
    return '';
  }

  String get customerContractDisplay {
    final mapContract = FormattingUtils.map(customerContract);
    if (mapContract != null) {
      return FormattingUtils.s(mapContract['contractName']).isNotEmpty
          ? FormattingUtils.s(mapContract['contractName'])
          : FormattingUtils.s(mapContract['nameCode']);
    }
    return '';
  }

  String get formattedFreightCharge =>
      FormattingUtils.money(FormattingUtils.freightCharge(charges));

  String get formattedTaxAmount =>
      FormattingUtils.money(FormattingUtils.taxAmount(charges));

  String get formattedTotalAmount =>
      FormattingUtils.money(FormattingUtils.totalAmount(charges));

  String get needPickupText => FormattingUtils.boolText(needPickup);
}
