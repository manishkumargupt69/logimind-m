class ApprovalModel {
  final String id;
  final String? documentName;
  final double? amount;
  final String? level;
  final String? status;
  final String? createdByRole;
  final String? createdAt;
  final String? jobSheetId;
  final String? materialRequestId;
  final String? gsrnId;
  final String? ormId;
  final String? approvedBy;
  final String? approvedAt;
  final String? rejectedBy;
  final String? rejectedAt;
  final double? approvedAmount;
  final String? remarks;
  final Department? department;
  final DocumentType? documentType;
  final List<ApprovalRole>? roles;
  final Map<String, dynamic>? rawJson;

  const ApprovalModel({
    required this.id,
    this.documentName,
    this.amount,
    this.level,
    this.status,
    this.createdByRole,
    this.createdAt,
    this.jobSheetId,
    this.materialRequestId,
    this.gsrnId,
    this.ormId,
    this.approvedBy,
    this.approvedAt,
    this.rejectedBy,
    this.rejectedAt,
    this.approvedAmount,
    this.remarks,
    this.department,
    this.documentType,
    this.roles,
    this.rawJson,
  });

  String get targetDocumentId {
    if (jobSheetId != null && jobSheetId.toString().trim().isNotEmpty && jobSheetId != 'null') {
      return jobSheetId.toString().trim();
    }
    if (materialRequestId != null && materialRequestId.toString().trim().isNotEmpty && materialRequestId != 'null') {
      return materialRequestId.toString().trim();
    }
    if (gsrnId != null && gsrnId.toString().trim().isNotEmpty && gsrnId != 'null') {
      return gsrnId.toString().trim();
    }
    if (ormId != null && ormId.toString().trim().isNotEmpty && ormId != 'null') {
      return ormId.toString().trim();
    }
    return id.trim();
  }

  bool get isApproved {
    final s = (status ?? '').toUpperCase();
    return s == 'APPROVED' || s == 'COMPLETED';
  }

  bool get isRejected {
    final s = (status ?? '').toUpperCase();
    return s == 'REJECTED';
  }

  bool get isPending {
    final s = (status ?? '').toUpperCase();
    return s == 'PENDING';
  }

  factory ApprovalModel.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic val) {
      if (val == null) return null;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString());
    }

    return ApprovalModel(
      id: json['id']?.toString() ?? '',
      documentName: json['documentName']?.toString(),
      amount: parseDouble(json['amount']),
      level: json['level']?.toString(),
      status: json['status']?.toString(),
      createdByRole: json['createdByRole']?.toString(),
      createdAt: json['createdAt']?.toString(),
      jobSheetId: json['jobSheetId']?.toString(),
      materialRequestId: json['materialRequestId']?.toString(),
      gsrnId: json['gsrnId']?.toString(),
      ormId: json['ormId']?.toString(),
      approvedBy: json['approvedBy']?.toString(),
      approvedAt: json['approvedAt']?.toString(),
      rejectedBy: json['rejectedBy']?.toString(),
      rejectedAt: json['rejectedAt']?.toString(),
      approvedAmount: parseDouble(json['approvedAmount']),
      remarks: json['remarks']?.toString(),
      department: json['department'] != null && json['department'] is Map<String, dynamic>
          ? Department.fromJson(json['department'] as Map<String, dynamic>)
          : null,
      documentType: json['documentType'] != null && json['documentType'] is Map<String, dynamic>
          ? DocumentType.fromJson(json['documentType'] as Map<String, dynamic>)
          : null,
      roles: json['role'] != null && json['role'] is List
          ? (json['role'] as List)
              .whereType<Map<String, dynamic>>()
              .map((i) => ApprovalRole.fromJson(i))
              .toList()
          : null,
      rawJson: json,
    );
  }
}

class Department {
  final String? nameCode;

  const Department({this.nameCode});

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      nameCode: json['nameCode']?.toString(),
    );
  }
}

class DocumentType {
  final String? codeValue;

  const DocumentType({this.codeValue});

  factory DocumentType.fromJson(Map<String, dynamic> json) {
    return DocumentType(
      codeValue: json['codeValue']?.toString(),
    );
  }
}

class ApprovalRole {
  final String? id;
  final RoleInfo? role;

  const ApprovalRole({
    this.id,
    this.role,
  });

  factory ApprovalRole.fromJson(Map<String, dynamic> json) {
    return ApprovalRole(
      id: json['id']?.toString(),
      role: json['role'] != null && json['role'] is Map<String, dynamic>
          ? RoleInfo.fromJson(json['role'] as Map<String, dynamic>)
          : null,
    );
  }
}

class RoleInfo {
  final String? nameCode;

  const RoleInfo({this.nameCode});

  factory RoleInfo.fromJson(Map<String, dynamic> json) {
    return RoleInfo(
      nameCode: json['nameCode']?.toString(),
    );
  }
}
