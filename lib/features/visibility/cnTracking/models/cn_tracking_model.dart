num? _parseNum(dynamic val) {
  if (val == null) return null;
  if (val is num) return val;
  return num.tryParse(val.toString());
}

class CnTrackingDataModel {
  final CnTrackingSummaryModel? cn;
  final CnTrackingRouteModel? route;
  final CnTrackingShipmentModel? shipment;
  final CnTrackingDeliveryModel? delivery;
  final CnTrackingCurrentMovementModel? currentMovement;
  final List<CnTrackingJourneyStepModel>? journey;
  final List<CnTrackingArticleItemModel>? articles;
  final List<CnTrackingDocumentModel>? documents;
  final CnTrackingSupportModel? support;
  final String? lastUpdated;

  CnTrackingDataModel({
    this.cn,
    this.route,
    this.shipment,
    this.delivery,
    this.currentMovement,
    this.journey,
    this.articles,
    this.documents,
    this.support,
    this.lastUpdated,
  });

  factory CnTrackingDataModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingDataModel(
      cn: json['cn'] is Map
          ? CnTrackingSummaryModel.fromJson(Map<String, dynamic>.from(json['cn'] as Map))
          : null,
      route: json['route'] is Map
          ? CnTrackingRouteModel.fromJson(Map<String, dynamic>.from(json['route'] as Map))
          : null,
      shipment: json['shipment'] is Map
          ? CnTrackingShipmentModel.fromJson(Map<String, dynamic>.from(json['shipment'] as Map))
          : null,
      delivery: json['delivery'] is Map
          ? CnTrackingDeliveryModel.fromJson(Map<String, dynamic>.from(json['delivery'] as Map))
          : null,
      currentMovement: json['currentMovement'] is Map
          ? CnTrackingCurrentMovementModel.fromJson(Map<String, dynamic>.from(json['currentMovement'] as Map))
          : null,
      journey: (json['journey'] as List?)
          ?.whereType<Map>()
          .map((e) => CnTrackingJourneyStepModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      articles: (json['articles'] as List?)
          ?.whereType<Map>()
          .map((e) => CnTrackingArticleItemModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      documents: (json['documents'] as List?)
          ?.whereType<Map>()
          .map((e) => CnTrackingDocumentModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      support: json['support'] is Map
          ? CnTrackingSupportModel.fromJson(Map<String, dynamic>.from(json['support'] as Map))
          : null,
      lastUpdated: json['lastUpdated'] as String?,
    );
  }
}

class CnTrackingSummaryModel {
  final String? cnNumber;
  final String? cnType;
  final String? status;
  final String? customer;
  final String? customerCode;
  final String? bookingDate;
  final String? service;

  CnTrackingSummaryModel({
    this.cnNumber,
    this.cnType,
    this.status,
    this.customer,
    this.customerCode,
    this.bookingDate,
    this.service,
  });

  factory CnTrackingSummaryModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingSummaryModel(
      cnNumber: json['cnNumber'] as String?,
      cnType: json['cnType'] as String?,
      status: json['status'] as String?,
      customer: json['customer'] as String?,
      customerCode: json['customerCode'] as String?,
      bookingDate: json['bookingDate'] as String?,
      service: json['service'] as String?,
    );
  }
}

class CnTrackingRouteModel {
  final CnTrackingBranchNodeModel? bookingBranch;
  final CnTrackingBranchNodeModel? currentLocation;
  final CnTrackingBranchNodeModel? destinationBranch;
  final String? totalDistance;
  final num? journeyProgress;
  final String? progressLabel;

  CnTrackingRouteModel({
    this.bookingBranch,
    this.currentLocation,
    this.destinationBranch,
    this.totalDistance,
    this.journeyProgress,
    this.progressLabel,
  });

  factory CnTrackingRouteModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingRouteModel(
      bookingBranch: json['bookingBranch'] is Map
          ? CnTrackingBranchNodeModel.fromJson(Map<String, dynamic>.from(json['bookingBranch'] as Map))
          : null,
      currentLocation: json['currentLocation'] is Map
          ? CnTrackingBranchNodeModel.fromJson(Map<String, dynamic>.from(json['currentLocation'] as Map))
          : null,
      destinationBranch: json['destinationBranch'] is Map
          ? CnTrackingBranchNodeModel.fromJson(Map<String, dynamic>.from(json['destinationBranch'] as Map))
          : null,
      totalDistance: json['totalDistance'] as String?,
      journeyProgress: _parseNum(json['journeyProgress']),
      progressLabel: json['progressLabel'] as String?,
    );
  }
}

class CnTrackingBranchNodeModel {
  final String? name;
  final String? type;

  CnTrackingBranchNodeModel({this.name, this.type});

  factory CnTrackingBranchNodeModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingBranchNodeModel(
      name: json['name'] as String?,
      type: json['type'] as String?,
    );
  }
}

class CnTrackingShipmentModel {
  final num? totalPackages;
  final num? totalWeight;
  final String? weightUom;
  final num? totalVolume;
  final num? articleCount;

  CnTrackingShipmentModel({
    this.totalPackages,
    this.totalWeight,
    this.weightUom,
    this.totalVolume,
    this.articleCount,
  });

  factory CnTrackingShipmentModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingShipmentModel(
      totalPackages: _parseNum(json['totalPackages']),
      totalWeight: _parseNum(json['totalWeight']),
      weightUom: json['weightUom'] as String?,
      totalVolume: _parseNum(json['totalVolume']),
      articleCount: _parseNum(json['articleCount']),
    );
  }
}

class CnTrackingDeliveryModel {
  final String? rdd;
  final String? edd;
  final String? podStatus;

  CnTrackingDeliveryModel({this.rdd, this.edd, this.podStatus});

  factory CnTrackingDeliveryModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingDeliveryModel(
      rdd: json['rdd'] as String?,
      edd: json['edd'] as String?,
      podStatus: json['podStatus'] as String?,
    );
  }
}

class CnTrackingCurrentMovementModel {
  final String? tripNumber;
  final String? status;
  final CnTrackingVehicleModel? vehicle;
  final CnTrackingExecutiveModel? deliveryExecutive;
  final String? currentLocation;
  final String? nextDestination;
  final String? eta;
  final String? lastUpdated;

  CnTrackingCurrentMovementModel({
    this.tripNumber,
    this.status,
    this.vehicle,
    this.deliveryExecutive,
    this.currentLocation,
    this.nextDestination,
    this.eta,
    this.lastUpdated,
  });

  factory CnTrackingCurrentMovementModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingCurrentMovementModel(
      tripNumber: json['tripNumber'] as String?,
      status: json['status'] as String?,
      vehicle: json['vehicle'] is Map
          ? CnTrackingVehicleModel.fromJson(Map<String, dynamic>.from(json['vehicle'] as Map))
          : null,
      deliveryExecutive: json['deliveryExecutive'] is Map
          ? CnTrackingExecutiveModel.fromJson(Map<String, dynamic>.from(json['deliveryExecutive'] as Map))
          : null,
      currentLocation: json['currentLocation'] as String?,
      nextDestination: json['nextDestination'] as String?,
      eta: json['eta'] as String?,
      lastUpdated: json['lastUpdated'] as String?,
    );
  }
}

class CnTrackingVehicleModel {
  final String? number;
  final String? type;

  CnTrackingVehicleModel({this.number, this.type});

  factory CnTrackingVehicleModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingVehicleModel(
      number: json['number'] as String?,
      type: json['type'] as String?,
    );
  }
}

class CnTrackingExecutiveModel {
  final String? name;
  final String? contact;

  CnTrackingExecutiveModel({this.name, this.contact});

  factory CnTrackingExecutiveModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingExecutiveModel(
      name: json['name'] as String?,
      contact: json['contact'] as String?,
    );
  }
}

class CnTrackingJourneyStepModel {
  final dynamic id;
  final String? title;
  final String? location;
  final String? dateTime;
  final String? status;
  final String? description;

  CnTrackingJourneyStepModel({
    this.id,
    this.title,
    this.location,
    this.dateTime,
    this.status,
    this.description,
  });

  factory CnTrackingJourneyStepModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingJourneyStepModel(
      id: json['id'],
      title: json['title'] as String?,
      location: json['location'] as String?,
      dateTime: json['dateTime'] as String?,
      status: json['status'] as String?,
      description: json['description'] as String?,
    );
  }
}

class CnTrackingArticleItemModel {
  final String? articleNumber;
  final String? description;
  final String? articleCategory;
  final num? quantity;
  final num? unitPrice;
  final num? totalPrice;

  CnTrackingArticleItemModel({
    this.articleNumber,
    this.description,
    this.articleCategory,
    this.quantity,
    this.unitPrice,
    this.totalPrice,
  });

  factory CnTrackingArticleItemModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingArticleItemModel(
      articleNumber: json['articleNumber'] as String?,
      description: json['description'] as String?,
      articleCategory: json['articleCategory'] as String?,
      quantity: _parseNum(json['quantity']),
      unitPrice: _parseNum(json['unitPrice']),
      totalPrice: _parseNum(json['totalPrice']),
    );
  }
}

class CnTrackingDocumentModel {
  final dynamic id;
  final String? name;
  final String? type;
  final String? documentNumber;
  final String? status;
  final String? date;

  CnTrackingDocumentModel({
    this.id,
    this.name,
    this.type,
    this.documentNumber,
    this.status,
    this.date,
  });

  factory CnTrackingDocumentModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingDocumentModel(
      id: json['id'],
      name: json['name'] as String?,
      type: json['type'] as String?,
      documentNumber: json['documentNumber'] as String?,
      status: json['status'] as String?,
      date: json['date'] as String?,
    );
  }
}

class CnTrackingSupportModel {
  final String? contactName;
  final String? phone;
  final String? email;

  CnTrackingSupportModel({this.contactName, this.phone, this.email});

  factory CnTrackingSupportModel.fromJson(Map<String, dynamic> json) {
    return CnTrackingSupportModel(
      contactName: json['contactName'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
    );
  }
}
