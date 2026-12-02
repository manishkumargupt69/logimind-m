class TripSheetModel {
  final String id;
  final String? tripSheetNumber;
  final String? vehicleId;
  final String? driverId;
  final String? branchId;
  final String? statusId;
  final String? fromDate;
  final String? toDate;
  final String? createdAt;
  final String? createdBy;
  final String? createdByRole;
  final String? companyName;
  final String? vehicleNumber;
  final String? driverNameCode;
  final String? branchNameCode;
  final String? statusCodeValue;
  final TripSheetVehicle? vehicle;
  final TripSheetDriver? driver;
  final TripSheetStatus? status;
  final TripSheetBranch? branch;
  final TripSheetCompany? company;

  TripSheetModel({
    required this.id,
    this.tripSheetNumber,
    this.vehicleId,
    this.driverId,
    this.branchId,
    this.statusId,
    this.fromDate,
    this.toDate,
    this.createdAt,
    this.createdBy,
    this.createdByRole,
    this.companyName,
    this.vehicleNumber,
    this.driverNameCode,
    this.branchNameCode,
    this.statusCodeValue,
    this.vehicle,
    this.driver,
    this.status,
    this.branch,
    this.company,
  });

  factory TripSheetModel.fromJson(Map<String, dynamic> json) {
    final vehicleObj = json['vehicle'] != null && json['vehicle'] is Map<String, dynamic>
        ? TripSheetVehicle.fromJson(json['vehicle'])
        : null;
    final driverObj = json['driver'] != null && json['driver'] is Map<String, dynamic>
        ? TripSheetDriver.fromJson(json['driver'])
        : null;
    final statusObj = json['status'] != null && json['status'] is Map<String, dynamic>
        ? TripSheetStatus.fromJson(json['status'])
        : null;
    final branchObj = json['branch'] != null && json['branch'] is Map<String, dynamic>
        ? TripSheetBranch.fromJson(json['branch'])
        : null;
    final companyObj = json['company'] != null && json['company'] is Map<String, dynamic>
        ? TripSheetCompany.fromJson(json['company'])
        : null;

    return TripSheetModel(
      id: (json['id'] ?? '').toString(),
      tripSheetNumber: json['tripSheetNumber']?.toString(),
      vehicleId: json['vehicleId']?.toString(),
      driverId: json['driverId']?.toString(),
      branchId: json['branchId']?.toString(),
      statusId: json['statusId']?.toString(),
      fromDate: json['fromDate']?.toString(),
      toDate: json['toDate']?.toString(),
      createdAt: json['createdAt']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdByRole: json['createdByRole']?.toString(),
      companyName: companyObj?.name ?? json['companyName']?.toString(),
      vehicleNumber: vehicleObj?.vehicleNumber ?? json['vehicleNumber']?.toString(),
      driverNameCode: driverObj?.nameCode ?? json['driverNameCode']?.toString(),
      branchNameCode: branchObj?.nameCode ?? json['branchNameCode']?.toString(),
      statusCodeValue: statusObj?.codeValue ?? json['statusCodeValue']?.toString(),
      vehicle: vehicleObj,
      driver: driverObj,
      status: statusObj,
      branch: branchObj,
      company: companyObj,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tripSheetNumber': tripSheetNumber,
      'vehicleId': vehicleId,
      'driverId': driverId,
      'branchId': branchId,
      'statusId': statusId,
      'fromDate': fromDate,
      'toDate': toDate,
      'createdAt': createdAt,
      'createdBy': createdBy,
      'createdByRole': createdByRole,
      'companyName': companyName,
      'vehicleNumber': vehicleNumber,
      'driverNameCode': driverNameCode,
      'branchNameCode': branchNameCode,
      'statusCodeValue': statusCodeValue,
      if (vehicle != null) 'vehicle': vehicle!.toJson(),
      if (driver != null) 'driver': driver!.toJson(),
      if (status != null) 'status': status!.toJson(),
      if (branch != null) 'branch': branch!.toJson(),
      if (company != null) 'company': company!.toJson(),
    };
  }
}

class TripSheetVehicle {
  final String id;
  final String? vehicleNumber;

  TripSheetVehicle({required this.id, this.vehicleNumber});

  factory TripSheetVehicle.fromJson(Map<String, dynamic> json) {
    return TripSheetVehicle(
      id: (json['id'] ?? '').toString(),
      vehicleNumber: json['vehicleNumber']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'vehicleNumber': vehicleNumber};
}

class TripSheetDriver {
  final String id;
  final String? nameCode;

  TripSheetDriver({required this.id, this.nameCode});

  factory TripSheetDriver.fromJson(Map<String, dynamic> json) {
    return TripSheetDriver(
      id: (json['id'] ?? '').toString(),
      nameCode: json['nameCode']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'nameCode': nameCode};
}

class TripSheetStatus {
  final String id;
  final String? codeValue;

  TripSheetStatus({required this.id, this.codeValue});

  factory TripSheetStatus.fromJson(Map<String, dynamic> json) {
    return TripSheetStatus(
      id: (json['id'] ?? '').toString(),
      codeValue: json['codeValue']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'codeValue': codeValue};
}

class TripSheetBranch {
  final String id;
  final String? nameCode;

  TripSheetBranch({required this.id, this.nameCode});

  factory TripSheetBranch.fromJson(Map<String, dynamic> json) {
    return TripSheetBranch(
      id: (json['id'] ?? '').toString(),
      nameCode: json['nameCode']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'nameCode': nameCode};
}

class TripSheetCompany {
  final String? name;

  TripSheetCompany({this.name});

  factory TripSheetCompany.fromJson(Map<String, dynamic> json) {
    return TripSheetCompany(
      name: json['name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {'name': name};
}
