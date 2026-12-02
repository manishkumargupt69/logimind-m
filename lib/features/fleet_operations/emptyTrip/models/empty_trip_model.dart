class EmptyTripModel {
  final String id;
  final String? tripNumber;
  final String? source;
  final String? destination;
  final String? routeName;
  final double? routeKm;
  final String? loadStatus;
  final String? ownershipType;
  final String? driverContact;
  final String? createdBy;
  final String? createdByRole;
  final String? createdAt;
  final String? startDate;
  final String? endDate;

  final EmptyTripCompany? company;
  final EmptyTripStatus? status;
  final EmptyTripVehicle? vehicle;
  final EmptyTripDriver? driver;
  final EmptyTripRoute? route;
  final EmptyTripTripSheet? tripSheet;

  EmptyTripModel({
    required this.id,
    this.tripNumber,
    this.source,
    this.destination,
    this.routeName,
    this.routeKm,
    this.loadStatus,
    this.ownershipType,
    this.driverContact,
    this.createdBy,
    this.createdByRole,
    this.createdAt,
    this.startDate,
    this.endDate,
    this.company,
    this.status,
    this.vehicle,
    this.driver,
    this.route,
    this.tripSheet,
  });

  factory EmptyTripModel.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic val) {
      if (val == null) return null;
      if (val is num) return val.toDouble();
      if (val is String) return double.tryParse(val);
      return null;
    }

    return EmptyTripModel(
      id: json['id']?.toString() ?? '',
      tripNumber: json['tripNumber']?.toString(),
      source: json['source']?.toString(),
      destination: json['destination']?.toString(),
      routeName: json['routeName']?.toString() ?? json['route']?['name']?.toString(),
      routeKm: parseDouble(json['routeKm']),
      loadStatus: json['loadStatus']?.toString(),
      ownershipType: json['ownershipType']?.toString(),
      driverContact: json['driverContact']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdByRole: json['createdByRole']?.toString(),
      createdAt: json['createdAt']?.toString(),
      startDate: json['startDate']?.toString(),
      endDate: json['endDate']?.toString(),
      company: json['company'] != null && json['company'] is Map<String, dynamic>
          ? EmptyTripCompany.fromJson(json['company'])
          : null,
      status: json['status'] != null && json['status'] is Map<String, dynamic>
          ? EmptyTripStatus.fromJson(json['status'])
          : null,
      vehicle: json['vehicle'] != null && json['vehicle'] is Map<String, dynamic>
          ? EmptyTripVehicle.fromJson(json['vehicle'])
          : null,
      driver: json['driver'] != null && json['driver'] is Map<String, dynamic>
          ? EmptyTripDriver.fromJson(json['driver'])
          : null,
      route: json['route'] != null && json['route'] is Map<String, dynamic>
          ? EmptyTripRoute.fromJson(json['route'])
          : null,
      tripSheet: json['tripSheet'] != null && json['tripSheet'] is Map<String, dynamic>
          ? EmptyTripTripSheet.fromJson(json['tripSheet'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tripNumber': tripNumber,
      'source': source,
      'destination': destination,
      'routeName': routeName,
      'routeKm': routeKm,
      'loadStatus': loadStatus,
      'ownershipType': ownershipType,
      'driverContact': driverContact,
      'createdBy': createdBy,
      'createdByRole': createdByRole,
      'createdAt': createdAt,
      'startDate': startDate,
      'endDate': endDate,
      if (company != null) 'company': company!.toJson(),
      if (status != null) 'status': status!.toJson(),
      if (vehicle != null) 'vehicle': vehicle!.toJson(),
      if (driver != null) 'driver': driver!.toJson(),
      if (route != null) 'route': route!.toJson(),
      if (tripSheet != null) 'tripSheet': tripSheet!.toJson(),
    };
  }

  String get statusCode => status?.codeValue ?? '—';
  String get vehicleNumber => vehicle?.vehicleNumber ?? '—';
  String get driverName => driver?.nameCode ?? '—';
  String get tripSheetNumber => tripSheet?.tripSheetNumber ?? '—';
  String get companyName => company?.name ?? '—';
  String get displayTitle => tripNumber != null && tripNumber!.isNotEmpty ? tripNumber! : '—';
}

class EmptyTripCompany {
  final String? name;
  EmptyTripCompany({this.name});
  factory EmptyTripCompany.fromJson(Map<String, dynamic> json) =>
      EmptyTripCompany(name: json['name']?.toString());
  Map<String, dynamic> toJson() => {'name': name};
}

class EmptyTripStatus {
  final String? id;
  final String? codeValue;
  EmptyTripStatus({this.id, this.codeValue});
  factory EmptyTripStatus.fromJson(Map<String, dynamic> json) =>
      EmptyTripStatus(id: json['id']?.toString(), codeValue: json['codeValue']?.toString());
  Map<String, dynamic> toJson() => {'id': id, 'codeValue': codeValue};
}

class EmptyTripVehicle {
  final String? id;
  final String? vehicleNumber;
  final String? vehicleTypeId;
  final String? vehicleTypeName;

  EmptyTripVehicle({
    this.id,
    this.vehicleNumber,
    this.vehicleTypeId,
    this.vehicleTypeName,
  });

  factory EmptyTripVehicle.fromJson(Map<String, dynamic> json) =>
      EmptyTripVehicle(
        id: json['id']?.toString(),
        vehicleNumber: json['vehicleNumber']?.toString(),
        vehicleTypeId: json['vehicleTypeId']?.toString() ?? json['vehicleType']?['id']?.toString(),
        vehicleTypeName: json['vehicleTypeName']?.toString() ??
            json['vehicleType']?['codeValue']?.toString() ??
            json['vehicleType']?['name']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleNumber': vehicleNumber,
        if (vehicleTypeId != null) 'vehicleTypeId': vehicleTypeId,
        if (vehicleTypeName != null) 'vehicleTypeName': vehicleTypeName,
      };
}

class EmptyTripDriver {
  final String? id;
  final String? nameCode;
  EmptyTripDriver({this.id, this.nameCode});
  factory EmptyTripDriver.fromJson(Map<String, dynamic> json) =>
      EmptyTripDriver(id: json['id']?.toString(), nameCode: json['nameCode']?.toString());
  Map<String, dynamic> toJson() => {'id': id, 'nameCode': nameCode};
}

class EmptyTripRoute {
  final String? id;
  final String? name;
  EmptyTripRoute({this.id, this.name});
  factory EmptyTripRoute.fromJson(Map<String, dynamic> json) =>
      EmptyTripRoute(id: json['id']?.toString(), name: json['name']?.toString());
  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

class EmptyTripTripSheet {
  final String? id;
  final String? tripSheetNumber;
  EmptyTripTripSheet({this.id, this.tripSheetNumber});
  factory EmptyTripTripSheet.fromJson(Map<String, dynamic> json) =>
      EmptyTripTripSheet(id: json['id']?.toString(), tripSheetNumber: json['tripSheetNumber']?.toString());
  Map<String, dynamic> toJson() => {'id': id, 'tripSheetNumber': tripSheetNumber};
}
