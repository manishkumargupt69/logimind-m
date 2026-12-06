class MechanicMasterItem {
  final String id;
  final String name;

  const MechanicMasterItem({
    required this.id,
    required this.name,
  });

  factory MechanicMasterItem.fromJson(Map<String, dynamic> json) {
    return MechanicMasterItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MechanicMasterItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class MechanicTaskItem {
  final String assignmentId;
  final String mechanicId;
  final String mechanicName;
  final String mechanicType;
  final String assignmentStatus;
  final String? startDate;
  final String? holdDate;
  final String? assignedAt;
  final String jobSheetId;
  final String jobSheetNumber;
  final String vehicleNumber;
  final String? vehicleInDate;
  final String? jobSheetDate;
  final String? jobSheetStatus;
  final String? branchName;
  final String? locationName;
  final String? workItemId;
  final String? workItemName;
  final String? workItemCode;
  final String? workSubGroupId;
  final String? workSubGroupName;
  final String? preventiveMaintenanceId;
  final String? workStatus;
  final bool isReassignable;

  const MechanicTaskItem({
    required this.assignmentId,
    required this.mechanicId,
    required this.mechanicName,
    this.mechanicType = '',
    this.assignmentStatus = '',
    this.startDate,
    this.holdDate,
    this.assignedAt,
    required this.jobSheetId,
    required this.jobSheetNumber,
    required this.vehicleNumber,
    this.vehicleInDate,
    this.jobSheetDate,
    this.jobSheetStatus,
    this.branchName,
    this.locationName,
    this.workItemId,
    this.workItemName,
    this.workItemCode,
    this.workSubGroupId,
    this.workSubGroupName,
    this.preventiveMaintenanceId,
    this.workStatus,
    this.isReassignable = true,
  });

  factory MechanicTaskItem.fromJson(Map<String, dynamic> json) {
    return MechanicTaskItem(
      assignmentId: json['assignmentId']?.toString() ?? '',
      mechanicId: json['mechanicId']?.toString() ?? '',
      mechanicName: json['mechanicName']?.toString() ?? '',
      mechanicType: json['mechanicType']?.toString() ?? '',
      assignmentStatus: json['assignmentStatus']?.toString() ?? '',
      startDate: json['startDate']?.toString(),
      holdDate: json['holdDate']?.toString(),
      assignedAt: json['assignedAt']?.toString(),
      jobSheetId: json['jobSheetId']?.toString() ?? '',
      jobSheetNumber: json['jobSheetNumber']?.toString() ?? '',
      vehicleNumber: json['vehicleNumber']?.toString() ?? '',
      vehicleInDate: json['vehicleInDate']?.toString(),
      jobSheetDate: json['jobSheetDate']?.toString(),
      jobSheetStatus: json['jobSheetStatus']?.toString(),
      branchName: json['branchName']?.toString() ?? json['locationName']?.toString(),
      locationName: json['locationName']?.toString(),
      workItemId: json['workItemId']?.toString(),
      workItemName: json['workItemName']?.toString(),
      workItemCode: json['workItemCode']?.toString(),
      workSubGroupId: json['workSubGroupId']?.toString(),
      workSubGroupName: json['workSubGroupName']?.toString(),
      preventiveMaintenanceId: json['preventiveMaintenanceId']?.toString(),
      workStatus: json['workStatus']?.toString(),
      isReassignable: json['isReassignable'] == true || json['isReassignable'] == 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'assignmentId': assignmentId,
    'mechanicId': mechanicId,
    'mechanicName': mechanicName,
    'mechanicType': mechanicType,
    'assignmentStatus': assignmentStatus,
    'startDate': startDate,
    'holdDate': holdDate,
    'assignedAt': assignedAt,
    'jobSheetId': jobSheetId,
    'jobSheetNumber': jobSheetNumber,
    'vehicleNumber': vehicleNumber,
    'vehicleInDate': vehicleInDate,
    'jobSheetDate': jobSheetDate,
    'jobSheetStatus': jobSheetStatus,
    'branchName': branchName,
    'locationName': locationName,
    'workItemId': workItemId,
    'workItemName': workItemName,
    'workItemCode': workItemCode,
    'workSubGroupId': workSubGroupId,
    'workSubGroupName': workSubGroupName,
    'preventiveMaintenanceId': preventiveMaintenanceId,
    'workStatus': workStatus,
    'isReassignable': isReassignable,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MechanicTaskItem &&
          runtimeType == other.runtimeType &&
          assignmentId == other.assignmentId;

  @override
  int get hashCode => assignmentId.hashCode;
}

class BulkReassignResult {
  final int reassignedCount;
  final String? reassignedToName;
  final String? reassignedToId;
  final List<Map<String, dynamic>> tasks;

  const BulkReassignResult({
    this.reassignedCount = 0,
    this.reassignedToName,
    this.reassignedToId,
    this.tasks = const [],
  });

  factory BulkReassignResult.fromJson(Map<String, dynamic> json) {
    final reassignedTo = json['reassignedTo'] as Map<String, dynamic>?;
    final tasksList = (json['tasks'] as List?)
        ?.whereType<Map<String, dynamic>>()
        .toList() ?? [];

    return BulkReassignResult(
      reassignedCount: json['reassignedCount'] is num
          ? (json['reassignedCount'] as num).toInt()
          : (int.tryParse(json['reassignedCount']?.toString() ?? '') ?? 0),
      reassignedToName: reassignedTo?['name']?.toString(),
      reassignedToId: reassignedTo?['id']?.toString(),
      tasks: tasksList,
    );
  }
}
