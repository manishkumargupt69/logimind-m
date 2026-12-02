import 'package:transportation/core/utils/formatting_utils.dart';

class BookingRequestModel {
  final String id;
  final String? bookingNo;
  final String? gcNumber;
  final bool isGCGenerated;
  final String? customerRefNo;
  final String? customerName;
  final String? consignorName;
  final String? consigneeName;
  final String? consignorAddress;
  final String? consigneeAddress;
  final String? pickupDateTime;
  final String? brDateTime;
  final String? createdAt;
  final String? rdd;
  final String? edd;
  final dynamic loadWeight;
  final dynamic loadWeightUom;
  final String? remarks;
  final String? createdBy;
  final bool? needPickup;
  final bool? dropByConsignor;
  final String? transportServiceTypeId;
  final String? serviceName;

  // Relations
  final CustomerInfo? customer;
  final CodeValueInfo? brStatus;
  final BranchInfo? servingBranch;
  final BranchInfo? bookingBranch;
  final BranchInfo? deliveryBranch;
  final CityInfo? consignorCity;
  final CityInfo? consigneeCity;
  final NameInfo? serviceNetwork;
  final VehicleTypeInfo? vehicleType;
  final CodeValueInfo? riskCover;
  final ContractInfo? customerContract;
  final TransportServiceTypeInfo? transportServiceType;
  final List<SubServiceEntry> transportSubService;
  final List<BookingCharge> charges;
  final List<BookingArticle> articles;
  final List<BookingInstruction> instructions;
  final List<BookingShipmentDetail> shipmentDetails;
  final dynamic invoice;

  /// Holds the complete original response map for fallback and backwards-compatibility.
  final Map<String, dynamic> rawJson;

  const BookingRequestModel({
    required this.id,
    this.bookingNo,
    this.gcNumber,
    this.isGCGenerated = false,
    this.customerRefNo,
    this.customerName,
    this.consignorName,
    this.consigneeName,
    this.consignorAddress,
    this.consigneeAddress,
    this.pickupDateTime,
    this.brDateTime,
    this.createdAt,
    this.rdd,
    this.edd,
    this.loadWeight,
    this.loadWeightUom,
    this.remarks,
    this.createdBy,
    this.needPickup,
    this.dropByConsignor,
    this.transportServiceTypeId,
    this.serviceName,
    this.customer,
    this.brStatus,
    this.servingBranch,
    this.bookingBranch,
    this.deliveryBranch,
    this.consignorCity,
    this.consigneeCity,
    this.serviceNetwork,
    this.vehicleType,
    this.riskCover,
    this.customerContract,
    this.transportServiceType,
    this.transportSubService = const [],
    this.charges = const [],
    this.articles = const [],
    this.instructions = const [],
    this.shipmentDetails = const [],
    this.invoice,
    this.rawJson = const {},
  });

  // ==========================================
  // Domain Getters
  // ==========================================

  String get displayBookingNo {
    if (bookingNo != null && bookingNo!.trim().isNotEmpty) {
      final b = bookingNo!.trim();
      return b.startsWith('#') ? b : '#$b';
    }
    return '#BR';
  }

  String get displayCustomerName {
    if (customerName != null && customerName!.trim().isNotEmpty) {
      return customerName!.trim();
    }
    if (customer?.nameCode != null && customer!.nameCode!.trim().isNotEmpty) {
      return customer!.nameCode!.trim();
    }
    return '—';
  }

  String get displayStatus {
    final statusVal = brStatus?.codeValue ??
        (rawJson['brStatus'] is String ? rawJson['brStatus'] as String : null) ??
        '';
    return statusVal.trim();
  }

  bool get isConfirmed => displayStatus.toLowerCase() == 'confirmed';

  bool get isSubmitted {
    final s = displayStatus.trim().toLowerCase();
    if (s == 'confirmed') return false;
    if (s == 'draft') return false;
    if (s == 'submitted') return true;
    return rawJson['submit'] == true;
  }

  String get displayPickupDate =>
      pickupDateTime ?? brDateTime ?? createdAt ?? '';

  String get formattedPickupDate =>
      FormattingUtils.formatDateTime(displayPickupDate);

  String get formattedRdd => FormattingUtils.formatDateTime(rdd);

  String get formattedEdd => FormattingUtils.formatDateTime(edd);

  String get formattedCreatedAt => FormattingUtils.formatDateTime(createdAt);

  String get routeText {
    final originBranch = servingBranch?.branchName ??
        bookingBranch?.branchName ??
        (rawJson['servingBranch'] is String ? rawJson['servingBranch'] as String : '');
    final delBranch = deliveryBranch?.branchName ??
        (rawJson['deliveryBranch'] is String ? rawJson['deliveryBranch'] as String : '');

    String route = [originBranch, delBranch].where((e) => e.isNotEmpty).join(' ➔ ');
    if (route.isEmpty) {
      final fromCity = consignorCity?.name ??
          (rawJson['consignor'] is Map ? rawJson['consignor']['city']?.toString() : '') ??
          '';
      final toCity = consigneeCity?.name ??
          (rawJson['consignee'] is Map ? rawJson['consignee']['city']?.toString() : '') ??
          '';
      route = [fromCity, toCity].where((e) => e.isNotEmpty).join(' ➔ ');
    }
    return route;
  }

  num get totalAmountValue => FormattingUtils.totalAmount(rawJson['Charge'] ?? rawJson['charges']);

  String get formattedTotalAmount => FormattingUtils.money(totalAmountValue);

  String get formattedFreightCharge =>
      FormattingUtils.money(FormattingUtils.freightCharge(rawJson['Charge'] ?? rawJson['charges']));

  String get formattedTaxAmount =>
      FormattingUtils.money(FormattingUtils.taxAmount(rawJson['Charge'] ?? rawJson['charges']));

  String get needPickupText => FormattingUtils.boolText(
        needPickup ??
            (dropByConsignor == false
                ? true
                : (dropByConsignor == true ? false : null)),
      );

  String get weightDisplay {
    final weightVal = loadWeight?.toString() ?? '';
    final uomVal = (loadWeightUom is Map ? loadWeightUom['codeValue'] : loadWeightUom)?.toString() ?? '';
    if (weightVal.isNotEmpty && weightVal != '0' && weightVal != 'null') {
      return uomVal.isNotEmpty ? '$weightVal $uomVal' : weightVal;
    }
    return '—';
  }

  String get serviceDisplay {
    final name = transportServiceType?.serviceName?.nameCode ??
        transportServiceType?.name ??
        serviceName ??
        (rawJson['transportServiceType'] is String ? rawJson['transportServiceType'] as String : '');
    return name.isNotEmpty ? name : '—';
  }

  String get extraMetricDisplay {
    if (isGCGenerated && (gcNumber?.isNotEmpty ?? false)) {
      return gcNumber!;
    }
    final vType = vehicleType?.vehicleType ??
        (rawJson['vehicleType'] is String ? rawJson['vehicleType'] as String : '');
    return vType.isNotEmpty ? vType : '—';
  }

  String get subServicesDisplay =>
      FormattingUtils.subServicesText(rawJson['transportSubService']);

  // ==========================================
  // Factory Deserialization
  // ==========================================

  factory BookingRequestModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? asMap(dynamic val) {
      if (val is Map) return Map<String, dynamic>.from(val);
      return null;
    }

    List<T> parseList<T>(dynamic val, T Function(Map<String, dynamic>) mapper) {
      if (val is! List) return [];
      return val
          .whereType<Map>()
          .map((e) => mapper(Map<String, dynamic>.from(e)))
          .toList();
    }

    return BookingRequestModel(
      id: FormattingUtils.s(json['id']),
      bookingNo: json['bookingNo']?.toString(),
      gcNumber: json['gcNumber']?.toString(),
      isGCGenerated: json['isGCGenerated'] == true,
      customerRefNo: json['customerRefNo']?.toString(),
      customerName: json['customerName']?.toString(),
      consignorName: json['consignorName']?.toString(),
      consigneeName: json['consigneeName']?.toString(),
      consignorAddress: json['consignorAddress']?.toString(),
      consigneeAddress: json['consigneeAddress']?.toString(),
      pickupDateTime: json['pickupDateTime']?.toString(),
      brDateTime: json['brDateTime']?.toString(),
      createdAt: json['createdAt']?.toString(),
      rdd: json['rdd']?.toString(),
      edd: json['edd']?.toString(),
      loadWeight: json['loadWeight'],
      loadWeightUom: json['loadWeightUom'],
      remarks: json['remarks']?.toString(),
      createdBy: json['createdBy']?.toString(),
      needPickup: json['needPickup'] is bool ? json['needPickup'] as bool : null,
      dropByConsignor: json['dropByConsignor'] is bool ? json['dropByConsignor'] as bool : null,
      transportServiceTypeId: json['transportServiceTypeId']?.toString(),
      serviceName: json['serviceName']?.toString(),
      customer: asMap(json['customer']) != null ? CustomerInfo.fromJson(asMap(json['customer'])!) : null,
      brStatus: asMap(json['brStatus']) != null ? CodeValueInfo.fromJson(asMap(json['brStatus'])!) : null,
      servingBranch: asMap(json['servingBranch']) != null ? BranchInfo.fromJson(asMap(json['servingBranch'])!) : null,
      bookingBranch: asMap(json['bookingBranch']) != null ? BranchInfo.fromJson(asMap(json['bookingBranch'])!) : null,
      deliveryBranch: asMap(json['deliveryBranch']) != null ? BranchInfo.fromJson(asMap(json['deliveryBranch'])!) : null,
      consignorCity: asMap(json['consignorCity']) != null ? CityInfo.fromJson(asMap(json['consignorCity'])!) : null,
      consigneeCity: asMap(json['consigneeCity']) != null ? CityInfo.fromJson(asMap(json['consigneeCity'])!) : null,
      serviceNetwork: asMap(json['serviceNetwork']) != null ? NameInfo.fromJson(asMap(json['serviceNetwork'])!) : null,
      vehicleType: asMap(json['vehicleType']) != null ? VehicleTypeInfo.fromJson(asMap(json['vehicleType'])!) : null,
      riskCover: asMap(json['riskCover']) != null ? CodeValueInfo.fromJson(asMap(json['riskCover'])!) : null,
      customerContract: asMap(json['customerContract']) != null ? ContractInfo.fromJson(asMap(json['customerContract'])!) : null,
      transportServiceType: asMap(json['transportServiceType']) != null
          ? TransportServiceTypeInfo.fromJson(asMap(json['transportServiceType'])!)
          : null,
      transportSubService: parseList(json['transportSubService'], SubServiceEntry.fromJson),
      charges: parseList(json['Charge'] ?? json['charges'], BookingCharge.fromJson),
      articles: parseList(json['articles'], BookingArticle.fromJson),
      instructions: parseList(json['instructions'], BookingInstruction.fromJson),
      shipmentDetails: parseList(json['shipmentDetails'], BookingShipmentDetail.fromJson),
      invoice: json['invoice'],
      rawJson: json,
    );
  }
}

// ==========================================
// Relation & Sub-Models
// ==========================================

class CustomerInfo {
  final String? nameCode;

  const CustomerInfo({this.nameCode});

  factory CustomerInfo.fromJson(Map<String, dynamic> json) {
    return CustomerInfo(
      nameCode: json['nameCode']?.toString(),
    );
  }
}

class CodeValueInfo {
  final String? codeValue;
  final String? id;

  const CodeValueInfo({this.codeValue, this.id});

  factory CodeValueInfo.fromJson(Map<String, dynamic> json) {
    return CodeValueInfo(
      codeValue: json['codeValue']?.toString(),
      id: json['id']?.toString(),
    );
  }
}

class BranchInfo {
  final String? branchName;
  final String? nameCode;
  final String? id;

  const BranchInfo({this.branchName, this.nameCode, this.id});

  factory BranchInfo.fromJson(Map<String, dynamic> json) {
    return BranchInfo(
      branchName: json['branchName']?.toString() ?? json['nameCode']?.toString(),
      nameCode: json['nameCode']?.toString(),
      id: json['id']?.toString(),
    );
  }
}

class CityInfo {
  final String? name;
  final String? id;

  const CityInfo({this.name, this.id});

  factory CityInfo.fromJson(Map<String, dynamic> json) {
    return CityInfo(
      name: json['name']?.toString(),
      id: json['id']?.toString(),
    );
  }
}

class NameInfo {
  final String? name;
  final String? id;

  const NameInfo({this.name, this.id});

  factory NameInfo.fromJson(Map<String, dynamic> json) {
    return NameInfo(
      name: json['name']?.toString(),
      id: json['id']?.toString(),
    );
  }
}

class VehicleTypeInfo {
  final String? vehicleType;
  final String? id;

  const VehicleTypeInfo({this.vehicleType, this.id});

  factory VehicleTypeInfo.fromJson(Map<String, dynamic> json) {
    return VehicleTypeInfo(
      vehicleType: json['vehicleType']?.toString(),
      id: json['id']?.toString(),
    );
  }
}

class ContractInfo {
  final String? contractName;
  final String? nameCode;
  final String? id;

  const ContractInfo({this.contractName, this.nameCode, this.id});

  factory ContractInfo.fromJson(Map<String, dynamic> json) {
    return ContractInfo(
      contractName: json['contractName']?.toString() ?? json['nameCode']?.toString(),
      nameCode: json['nameCode']?.toString(),
      id: json['id']?.toString(),
    );
  }
}

class TransportServiceTypeInfo {
  final CustomerInfo? serviceName;
  final String? name;

  const TransportServiceTypeInfo({this.serviceName, this.name});

  factory TransportServiceTypeInfo.fromJson(Map<String, dynamic> json) {
    return TransportServiceTypeInfo(
      serviceName: json['serviceName'] is Map
          ? CustomerInfo.fromJson(Map<String, dynamic>.from(json['serviceName'] as Map))
          : null,
      name: json['name']?.toString(),
    );
  }
}

class SubServiceEntry {
  final NameInfo? subService;

  const SubServiceEntry({this.subService});

  factory SubServiceEntry.fromJson(Map<String, dynamic> json) {
    return SubServiceEntry(
      subService: json['subService'] is Map
          ? NameInfo.fromJson(Map<String, dynamic>.from(json['subService'] as Map))
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        if (subService != null)
          'subService': {
            'name': subService?.name,
            'id': subService?.id,
          },
      };
}

class BookingCharge {
  final String? chargeName;
  final bool? isAutoPopulated;
  final dynamic chargeRate;
  final dynamic chargeValue;
  final dynamic taxRate;
  final dynamic taxValue;
  final dynamic totalAmount;
  final dynamic chargeType;

  const BookingCharge({
    this.chargeName,
    this.isAutoPopulated,
    this.chargeRate,
    this.chargeValue,
    this.taxRate,
    this.taxValue,
    this.totalAmount,
    this.chargeType,
  });

  String get displayName {
    if (chargeName != null && chargeName!.isNotEmpty) return chargeName!;
    if (chargeType is Map) {
      return FormattingUtils.s(chargeType['nameCode'] ?? chargeType['name']);
    }
    return FormattingUtils.s(chargeType).isNotEmpty ? FormattingUtils.s(chargeType) : 'Charge';
  }

  factory BookingCharge.fromJson(Map<String, dynamic> json) {
    return BookingCharge(
      chargeName: json['chargeName']?.toString(),
      isAutoPopulated: json['isAutoPopulated'] == true,
      chargeRate: json['chargeRate'],
      chargeValue: json['chargeValue'],
      taxRate: json['taxRate'],
      taxValue: json['taxValue'],
      totalAmount: json['totalAmount'],
      chargeType: json['chargeType'],
    );
  }

  Map<String, dynamic> toJson() => {
        'chargeName': chargeName,
        'isAutoPopulated': isAutoPopulated,
        'chargeRate': chargeRate,
        'chargeValue': chargeValue,
        'taxRate': taxRate,
        'taxValue': taxValue,
        'totalAmount': totalAmount,
        'chargeType': chargeType,
      };
}

class BookingArticle {
  final String? articleName;
  final dynamic quantity;
  final dynamic unitPrice;
  final dynamic totalPrice;
  final dynamic item;

  const BookingArticle({
    this.articleName,
    this.quantity,
    this.unitPrice,
    this.totalPrice,
    this.item,
  });

  String get displayName {
    if (articleName != null && articleName!.isNotEmpty) return articleName!;
    if (item is Map) {
      return FormattingUtils.s(item['codeValue'] ?? item['nameCode'] ?? item['name']);
    }
    return FormattingUtils.s(item).isNotEmpty ? FormattingUtils.s(item) : 'Article';
  }

  factory BookingArticle.fromJson(Map<String, dynamic> json) {
    return BookingArticle(
      articleName: json['articleName']?.toString(),
      quantity: json['quantity'],
      unitPrice: json['unitPrice'],
      totalPrice: json['totalPrice'],
      item: json['item'],
    );
  }
}

class BookingInstruction {
  final String? instructionName;
  final bool? isAutoPopulated;
  final dynamic instructionType;
  final String? description;
  final String? instruction;

  const BookingInstruction({
    this.instructionName,
    this.isAutoPopulated,
    this.instructionType,
    this.description,
    this.instruction,
  });

  String get displayType {
    if (instructionType is Map) {
      return FormattingUtils.s(instructionType['codeValue'] ?? instructionType['name']);
    }
    final s = FormattingUtils.s(instructionType);
    return s.isNotEmpty ? s : 'Instruction';
  }

  String get displayDescription {
    if (instructionName != null && instructionName!.isNotEmpty) return instructionName!;
    if (instruction != null && instruction!.isNotEmpty) return instruction!;
    return description ?? '';
  }

  factory BookingInstruction.fromJson(Map<String, dynamic> json) {
    return BookingInstruction(
      instructionName: json['instructionName']?.toString(),
      isAutoPopulated: json['isAutoPopulated'] == true,
      instructionType: json['instructionType'],
      description: json['description']?.toString(),
      instruction: json['instruction']?.toString(),
    );
  }
}

class BookingShipmentDetail {
  final String? ghuName;
  final String? ghuDescription;
  final dynamic quantity;
  final dynamic goodsValue;
  final dynamic weight;

  const BookingShipmentDetail({
    this.ghuName,
    this.ghuDescription,
    this.quantity,
    this.goodsValue,
    this.weight,
  });

  factory BookingShipmentDetail.fromJson(Map<String, dynamic> json) {
    return BookingShipmentDetail(
      ghuName: json['ghuName']?.toString(),
      ghuDescription: json['ghuDescription']?.toString(),
      quantity: json['quantity'],
      goodsValue: json['goodsValue'],
      weight: json['weight'],
    );
  }
}
