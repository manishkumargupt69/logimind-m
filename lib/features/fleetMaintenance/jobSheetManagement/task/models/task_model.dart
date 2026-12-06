class MechanicTask {
  final String id;
  final String jobSheetId;
  final String mechanicId;
  final String? mechanicType;
  final String? name;
  final String? email;
  final String? phone;
  final String? startDate;
  final String? endDate;
  final String? holdDate;
  final String? resumeDate;
  final String? statusId;
  final String? workSubGroupId;
  final String? workItemId;
  final String? createdAt;
  final TaskStatus? status;
  final TaskWorkSubGroup? workSubGroup;
  final TaskWorkItem? workItem;
  final TaskJobSheet? jobSheet;

  MechanicTask({
    required this.id,
    required this.jobSheetId,
    required this.mechanicId,
    this.mechanicType,
    this.name,
    this.email,
    this.phone,
    this.startDate,
    this.endDate,
    this.holdDate,
    this.resumeDate,
    this.statusId,
    this.workSubGroupId,
    this.workItemId,
    this.createdAt,
    this.status,
    this.workSubGroup,
    this.workItem,
    this.jobSheet,
  });

  factory MechanicTask.fromJson(Map<String, dynamic> json) {
    return MechanicTask(
      id: json['id']?.toString() ?? '',
      jobSheetId: json['jobSheetId']?.toString() ?? '',
      mechanicId: json['mechanicId']?.toString() ?? '',
      mechanicType: json['mechanicType']?.toString(),
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      startDate: json['startDate']?.toString(),
      endDate: json['endDate']?.toString(),
      holdDate: json['holdDate']?.toString(),
      resumeDate: json['resumeDate']?.toString(),
      statusId: json['statusId']?.toString(),
      workSubGroupId: json['workSubGroupId']?.toString(),
      workItemId: (json['workItemId'] ?? json['workItem']?['id'])?.toString(),
      createdAt: json['createdAt']?.toString(),
      status: json['status'] != null && json['status'] is Map<String, dynamic>
          ? TaskStatus.fromJson(json['status'])
          : null,
      workSubGroup: json['workSubGroup'] != null && json['workSubGroup'] is Map<String, dynamic>
          ? TaskWorkSubGroup.fromJson(json['workSubGroup'])
          : null,
      workItem: json['workItem'] != null && json['workItem'] is Map<String, dynamic>
          ? TaskWorkItem.fromJson(json['workItem'])
          : null,
      jobSheet: json['jobSheet'] != null && json['jobSheet'] is Map<String, dynamic>
          ? TaskJobSheet.fromJson(json['jobSheet'])
          : null,
    );
  }
}

class TaskWorkSubGroup {
  final String? id;
  final String? itemSubGroupName;
  final String? nameCode;

  TaskWorkSubGroup({
    this.id,
    this.itemSubGroupName,
    this.nameCode,
  });

  factory TaskWorkSubGroup.fromJson(Map<String, dynamic> json) => TaskWorkSubGroup(
        id: json['id']?.toString(),
        itemSubGroupName: json['itemSubGroupName']?.toString(),
        nameCode: json['nameCode']?.toString(),
      );
}

class TaskStatus {
  final String? codeValue;
  TaskStatus({this.codeValue});
  factory TaskStatus.fromJson(Map<String, dynamic> json) =>
      TaskStatus(codeValue: json['codeValue']?.toString());
}

class TaskWorkItem {
  final String? itemName;
  TaskWorkItem({this.itemName});
  factory TaskWorkItem.fromJson(Map<String, dynamic> json) =>
      TaskWorkItem(itemName: json['itemName']?.toString());
}

class TaskJobSheet {
  final String? jobSheetNumber;
  final String? vehicleNumber;
  final String? vehicleInDate;
  final String? locationName;

  TaskJobSheet({
    this.jobSheetNumber,
    this.vehicleNumber,
    this.vehicleInDate,
    this.locationName,
  });

  factory TaskJobSheet.fromJson(Map<String, dynamic> json) {
    return TaskJobSheet(
      jobSheetNumber: json['jobSheetNumber']?.toString(),
      vehicleNumber: json['vehicleNumber']?.toString(),
      vehicleInDate: json['vehicleInDate']?.toString(),
      locationName: json['locationName']?.toString(),
    );
  }
}

class TaskAudioDetails {
  final String instructionAudioPath;
  final String driverComplaintAudioPath;

  const TaskAudioDetails({
    this.instructionAudioPath = '',
    this.driverComplaintAudioPath = '',
  });
}
