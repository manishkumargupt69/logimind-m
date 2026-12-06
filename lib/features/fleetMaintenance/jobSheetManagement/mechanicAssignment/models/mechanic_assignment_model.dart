class WorkItemOption {
  final String workItemId;
  final String itemName;
  final String? workSubGroupId;
  final String? workSubGroupName;

  WorkItemOption({
    required this.workItemId,
    required this.itemName,
    this.workSubGroupId,
    this.workSubGroupName,
  });    

  factory WorkItemOption.fromJson(Map<String, dynamic> json) {

    return WorkItemOption(
      workItemId: (json['workItemId'] ?? json['id'] ?? '').toString(),
      itemName: (json['workItem']?['itemName'] ?? json['itemName'] ?? '').toString(),
      workSubGroupId: json['workSubGroup']?['id']?.toString() ?? json['workSubGroupId']?.toString(),
      workSubGroupName: json['workSubGroup']?['itemWorkSubGroup']?['codeValue']?.toString(),
    );
  }
}

class JobSheetWorkItem {
  final String id;
  final String jobSheetId;
  final String? jobSheetNumber;
  final String? vehicleNumber;
  final String? itemName;
  final String? workItemId;
  final String? workSubGroupName;
  final String? assignmentId;
  final String? status;
  final String? assignedMechanicName;
  final String? startDate;
  final String? holdDate;

  JobSheetWorkItem({
    required this.id,
    required this.jobSheetId,
    this.jobSheetNumber,
    this.vehicleNumber,
    this.itemName,
    this.workItemId,
    this.workSubGroupName,
    this.assignmentId,
    this.status,
    this.assignedMechanicName,
    this.startDate,
    this.holdDate,
  });

  factory JobSheetWorkItem.fromJson(Map<String, dynamic> json) {
    return JobSheetWorkItem(
      id: json['id']?.toString() ?? '',
      jobSheetId: (json['jobSheetId'] ?? json['jobSheet']?['id'] ?? '').toString(),
      jobSheetNumber: json['jobSheet']?['jobSheetNumber']?.toString(),
      vehicleNumber: json['jobSheet']?['vehicleNumber']?.toString(),
      itemName: json['workItem']?['itemName']?.toString() ?? json['workItemName']?.toString(),
      workItemId: json['workItemId']?.toString(),
      workSubGroupName: (json['workGroup']?['itemSubGroupName'] ??
              json['workSubGroup']?['itemSubGroupName'] ??
              (json['workSubGroup'] ?? json['workGroup'])?['itemWorkSubGroup']?['codeValue'])
          ?.toString(),
      assignmentId: (json['assignmentId'] ?? json['id'])?.toString(),
      status: json['status']?['codeValue']?.toString(),
      assignedMechanicName: json['name']?.toString(),
      startDate: json['startDate']?.toString(),
      holdDate: json['holdDate']?.toString(),
    );
  }
}

class MechanicOption {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? mechanicType;
  final bool isActive;
  final List<String> skills;

  MechanicOption({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.mechanicType,
    required this.isActive,
    required this.skills,
  });

  factory MechanicOption.fromJson(Map<String, dynamic> json) {
    var skillMatrix = json['skillMatrix'] as List? ?? [];
    List<String> skillList = skillMatrix.map((skill) {
      if (skill is Map) {
        return skill['skillLevel']?['codeValue']?.toString() ?? '';
      }
      return '';
    }).where((skillName) => skillName.isNotEmpty).toList();

    return MechanicOption(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      mechanicType: json['mechanicType'] is Map
          ? json['mechanicType']['codeValue']?.toString()
          : null,
      isActive: json['isActive'] == true,
      skills: skillList,
    );
  }
}
