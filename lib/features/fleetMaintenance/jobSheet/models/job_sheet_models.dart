 class JobSheetSearchResponse {
  final String? status;
  final String? message;
  final JobSheetSearchData? data;

  JobSheetSearchResponse({this.status, this.message, this.data});

  factory JobSheetSearchResponse.fromJson(Map<String, dynamic> json) {
    return JobSheetSearchResponse(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      data: json['data'] is Map<String, dynamic>
          ? JobSheetSearchData.fromJson(Map<String, dynamic>.from(json['data']))
          : null,
    );
  }
}

class JobSheetSearchData {
  final List<JobSheetRecord> data;
  final int totalRecords;
  final int totalPages;
  final int currentPage;

  JobSheetSearchData({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
    required this.currentPage,
  });

  factory JobSheetSearchData.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final list = rawList is List
        ? rawList
        .whereType<Map>()
        .map((e) => JobSheetRecord.fromJson(Map<String, dynamic>.from(e)))
        .toList()
        : <JobSheetRecord>[];
    return JobSheetSearchData(
      data: list,
      totalRecords: _toInt(json['totalRecords']) ?? 0,
      totalPages: _toInt(json['totalPages']) ?? 1,
      currentPage: _toInt(json['currentPage']) ?? 1,
    );
  }
}

class JobSheetRecord {
  // 1. Identifiers & References
  final String id;
  final String jobSheetNumber;
  final String? locationId;
  final String? locationName;
  final String? vehicleId;
  final String? vehicleNumber;
  final String? typeId;
  final String? storeId;

  // 2. Workshop & Vendor info
  final String? workshopType;      // OWN or VENDOR
  final String? workshopVendorId;
  final String? vendorName;

  // 3. Driver Info
  final String? driverId;
  final String? driverName;
  final String? driverMobile;

  // 4. Timestamps & Schedule
  final String? vehicleInDate;
  final String? vehicleOutDate;
  final String? expectedCompletionDate;
  final String? actualCompletionDate;

  // 5. Odometer & Mileage Readings
  final int? prevKmReading;
  final int? kmReading;
  final int? addKmRun;
  final int? kmRun;

  // 6. Supervisors & Comments
  final String? supervisorId;
  final String? supervisorName;
  final String? tyreSupervisorId;
  final String? bodySupervisorId;
  final String? bodySupervisorName;
  final String? remarks;

  // 7. Audit & Creator metadata
  final int? clientId;
  final String? companyId;
  final String? createdById;
  final String? createdBy;
  final String? createdByRole;
  final String? createdAt;
  final String? updateBy;
  final String? updateAt;
  final String? tripSheetNumber;
  final String? tripSheetStatus;
  final String? lastJobSheetNo;
  final Map<String, dynamic>? status;
  final Map<String, dynamic>? tyreSupervisor;
  final String? vehicleModelName;
  final int? totalTyres;

  JobSheetRecord({
    required this.id,
    required this.jobSheetNumber,
    this.locationId,
    this.locationName,
    this.vehicleId,
    this.vehicleNumber,
    this.typeId,
    this.storeId,
    this.workshopType,
    this.workshopVendorId,
    this.vendorName,
    this.driverId,
    this.driverName,
    this.driverMobile,
    this.vehicleInDate,
    this.vehicleOutDate,
    this.prevKmReading,
    this.kmReading,
    this.addKmRun,
    this.kmRun,
    this.expectedCompletionDate,
    this.actualCompletionDate,
    this.supervisorId,
    this.supervisorName,
    this.tyreSupervisorId,
    this.bodySupervisorId,
    this.bodySupervisorName,
    this.remarks,
    this.clientId,
    this.companyId,
    this.createdById,
    this.createdBy,
    this.createdByRole,
    this.createdAt,
    this.updateBy,
    this.updateAt,
    this.tripSheetNumber,
    this.tripSheetStatus,
    this.lastJobSheetNo,
    this.status,
    this.tyreSupervisor,
    this.vehicleModelName,
    this.totalTyres,
  });

  factory JobSheetRecord.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? parsedStatus;
    if (json['status'] is Map) {
      parsedStatus = Map<String, dynamic>.from(json['status']);
    } else if (json['status'] is String) {
      parsedStatus = {'codeValue': json['status']};
    } else if (json['submit'] != null) {
      final isSubmitted = json['submit'] == true || json['submit'] == 1 || json['submit'] == 'true';
      parsedStatus = {'codeValue': isSubmitted ? 'SUBMITTED' : 'DRAFT'};
    }

    final jsNumber = json['jobSheetNumber']?.toString() ??
        json['tyrejobSheetNumber']?.toString() ??
        '';

    final locName = json['locationName']?.toString() ??
        json['location']?['locationName']?.toString();

    final locId = json['locationId']?.toString() ??
        json['location']?['id']?.toString();

    final model = json['modelName']?.toString() ??
        json['vehicleModelName']?.toString() ??
        json['vehicle']?['model']?['modelName']?.toString();

    final tyres = _toInt(json['totalTyres']) ?? _toInt(json['vehicle']?['totalTyres']);

    final supName = json['supervisorName']?.toString() ??
        json['tyreSupervisorName']?.toString() ??
        json['tyreSupervisor']?['name']?.toString();

    return JobSheetRecord(
      id: json['id']?.toString() ?? '',
      jobSheetNumber: jsNumber,
      locationId: locId,
      locationName: locName,
      vehicleId: json['vehicleId']?.toString(),
      vehicleNumber: json['vehicleNumber']?.toString(),
      typeId: json['typeId']?.toString(),
      storeId: json['storeId']?.toString(),
      workshopType: json['workshopType']?.toString() ?? 'OWN',
      workshopVendorId: json['workshopVendorId']?.toString(),
      vendorName: json['vendorName']?.toString(),
      driverId: json['driverId']?.toString(),
      driverName: json['driverName']?.toString(),
      driverMobile: json['driverMobile']?.toString(),
      vehicleInDate: json['vehicleInDate']?.toString(),
      vehicleOutDate: json['vehicleOutDate']?.toString(),
      prevKmReading: _toInt(json['prevKmReading']),
      kmReading: _toInt(json['kmReading']),
      addKmRun: _toInt(json['addKmRun']),
      kmRun: _toInt(json['kmRun']),
      expectedCompletionDate: json['expectedCompletionDate']?.toString(),
      actualCompletionDate: json['actualCompletionDate']?.toString(),
      supervisorId: json['supervisorId']?.toString() ?? json['tyreSupervisorId']?.toString(),
      supervisorName: supName,
      tyreSupervisorId: json['tyreSupervisorId']?.toString() ?? json['tyreSupervisor']?['id']?.toString(),
      bodySupervisorId: json['bodySupervisorId']?.toString(),
      bodySupervisorName: json['bodySupervisorName']?.toString(),
      remarks: json['remarks']?.toString(),
      clientId: _toInt(json['clientId']),
      companyId: json['companyId']?.toString(),
      tripSheetNumber: json['tripSheetNumber']?.toString(),
      tripSheetStatus: json['tripSheetStatus']?.toString(),
      lastJobSheetNo: json['lastJobSheetNo']?.toString(),
      status: parsedStatus,
      tyreSupervisor: json['tyreSupervisor'] is Map ? Map<String, dynamic>.from(json['tyreSupervisor']) : null,
      vehicleModelName: model,
      totalTyres: tyres,
      createdById: json['createdById']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdByRole: json['createdByRole']?.toString(),
      createdAt: json['createdAt']?.toString(),
      updateBy: json['updateBy']?.toString(),
      updateAt: json['updateAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'jobSheetNumber': jobSheetNumber,
      'locationId': locationId,
      'locationName': locationName,
      'vehicleId': vehicleId,
      'vehicleNumber': vehicleNumber,
      'typeId': typeId,
      'storeId': storeId,
      'workshopType': workshopType,
      'workshopVendorId': workshopVendorId,
      'vendorName': vendorName,
      'driverId': driverId,
      'driverName': driverName,
      'driverMobile': driverMobile,
      'vehicleInDate': vehicleInDate,
      'vehicleOutDate': vehicleOutDate,
      'prevKmReading': prevKmReading,
      'kmReading': kmReading,
      'addKmRun': addKmRun,
      'kmRun': kmRun,
      'expectedCompletionDate': expectedCompletionDate,
      'actualCompletionDate': actualCompletionDate,
      'supervisorId': supervisorId,
      'supervisorName': supervisorName,
      'tyreSupervisorId': tyreSupervisorId,
      'bodySupervisorId': bodySupervisorId,
      'bodySupervisorName': bodySupervisorName,
      'remarks': remarks,
      'clientId': clientId,
      'companyId': companyId,
      'tripSheetNumber': tripSheetNumber,
      'tripSheetStatus': tripSheetStatus,
      'lastJobSheetNo': lastJobSheetNo,
      'status': status,
      'tyreSupervisor': tyreSupervisor,
      'vehicleModelName': vehicleModelName,
      'totalTyres': totalTyres,
      'createdById': createdById,
      'createdBy': createdBy,
      'createdByRole': createdByRole,
      'createdAt': createdAt,
      'updateBy': updateBy,
      'updateAt': updateAt,
    };
  }
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}