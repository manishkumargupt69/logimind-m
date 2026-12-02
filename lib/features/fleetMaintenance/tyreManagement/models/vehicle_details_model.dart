String? _safeString(dynamic value) {
  if (value == null) return null;
  if (value is String) return value;
  if (value is Map) {
    return value['codeValue']?.toString() ?? 
           value['vehicleNumber']?.toString() ?? 
           value['nameCode']?.toString() ?? 
           value['id']?.toString();
  }
  return value.toString();
}

class VehicleDetailsResponse {
  final String? status;
  final String? message;
  final VehicleData? data;

  VehicleDetailsResponse({this.status, this.message, this.data});

  factory VehicleDetailsResponse.fromJson(Map<String, dynamic> json) {
    return VehicleDetailsResponse(
      status: _safeString(json['status']),
      message: _safeString(json['message']),
      data: json['data'] != null ? VehicleData.fromJson(json['data']) : null,
    );
  }
}

class VehicleData {
  final VehicleDetails? data;

  VehicleData({this.data});

  factory VehicleData.fromJson(Map<String, dynamic> json) {
    return VehicleData(
      data: json['data'] != null ? VehicleDetails.fromJson(json['data']) : null,
    );
  }
}

class VehicleModelInfo {
  final String? id;
  final String? modelName;
  final int? totalTyres;
  final int? noOfTyresWithoutStephne;
  final int? noOfStephne;

  VehicleModelInfo({
    this.id,
    this.modelName,
    this.totalTyres,
    this.noOfTyresWithoutStephne,
    this.noOfStephne,
  });

  factory VehicleModelInfo.fromJson(Map<String, dynamic> json) {
    return VehicleModelInfo(
      id: _safeString(json['id']),
      modelName: _safeString(json['modelName']),
      totalTyres: json['totalTyres'] as int?,
      noOfTyresWithoutStephne: (json['noOfTyresWithoutStephne'] ?? json['noOfTyresWithoutStepney']) as int?,
      noOfStephne: (json['noOfStephne'] ?? json['noOfStepney']) as int?,
    );
  }
}

class VehicleDetails {
  final String? id;
  final String? vehicleNumber;
  final double? totalKilometer;
  final int? noOfTyresWithoutStepney;
  final int? noOfStepney;
  final VehicleModelInfo? model;
  final List<CurrentTyre>? currentTyres;

  VehicleDetails({
    this.id,
    this.vehicleNumber,
    this.totalKilometer,
    this.noOfTyresWithoutStepney,
    this.noOfStepney,
    this.model,
    this.currentTyres,
  });

  factory VehicleDetails.fromJson(Map<String, dynamic> json) {
    return VehicleDetails(
      id: _safeString(json['id']),
      vehicleNumber: _safeString(json['vehicleNumber']),
      totalKilometer: (json['totalKilometer'] as num?)?.toDouble(),
      noOfTyresWithoutStepney: json['noOfTyresWithoutStepney'] as int?,
      noOfStepney: json['noOfStepney'] as int?,
      model: json['model'] != null ? VehicleModelInfo.fromJson(json['model']) : null,
      currentTyres: json['currentTyres'] != null
          ? (json['currentTyres'] as List)
              .map((tyreJson) => CurrentTyre.fromJson(tyreJson))
              .toList()
          : null,
    );
  }
}

class TyrePosition {
  final String? wheelPositionId;
  final WheelPosition? wheelPosition;

  TyrePosition({this.wheelPositionId, this.wheelPosition});

  factory TyrePosition.fromJson(Map<String, dynamic> json) {
    return TyrePosition(
      wheelPositionId: _safeString(json['wheelPositionId']),
      wheelPosition: json['wheelPosition'] != null
          ? WheelPosition.fromJson(json['wheelPosition'])
          : null,
    );
  }
}

class CurrentTyre {
  final String? id;
  final String? tyreNumber;
  final bool? stepney;
  final double? currentKms;
  final double? currentDepth;
  final String? wheelPositionId;
  final String? currentLocationId;
  final WheelPosition? wheelPosition;

  CurrentTyre({
    this.id,
    this.tyreNumber,
    this.stepney,
    this.currentKms,
    this.currentDepth,
    this.wheelPositionId,
    this.currentLocationId,
    this.wheelPosition,
  });

  factory CurrentTyre.fromJson(Map<String, dynamic> json) {
    return CurrentTyre(
      id: _safeString(json['id']),
      tyreNumber: _safeString(json['tyreNumber']),
      stepney: json['stepney'] as bool?,
      currentKms: (json['currentKms'] as num?)?.toDouble(),
      currentDepth: (json['currentDepth'] as num?)?.toDouble(),
      wheelPositionId: _safeString(json['wheelPositionId']),
      currentLocationId: _safeString(json['currentLocationId']),
      wheelPosition: json['wheelPosition'] != null
          ? WheelPosition.fromJson(json['wheelPosition'])
          : null,
    );
  }
}

class WheelPosition {
  final String? id;
  final String? codeValue;

  WheelPosition({this.id, this.codeValue});

  factory WheelPosition.fromJson(Map<String, dynamic> json) {
    return WheelPosition(
      id: _safeString(json['id']),
      codeValue: _safeString(json['codeValue']),
    );
  }
}
