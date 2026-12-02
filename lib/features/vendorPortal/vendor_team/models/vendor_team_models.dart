class VendorTeamSearchResponse {
  final String? status;
  final String? message;
  final VendorTeamSearchData? data;

  VendorTeamSearchResponse({
    this.status,
    this.message,
    this.data,
  });

  factory VendorTeamSearchResponse.fromJson(Map<String, dynamic> json) {
    return VendorTeamSearchResponse(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      data: json['data'] is Map<String, dynamic>
          ? VendorTeamSearchData.fromJson(Map<String, dynamic>.from(json['data']))
          : null,
    );
  }
}

class VendorTeamSearchData {
  final List<VendorTeamMember> data;
  final int totalRecords;
  final int totalPages;
  final int currentPage;

  VendorTeamSearchData({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
    required this.currentPage,
  });

  factory VendorTeamSearchData.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final list = rawList is List
        ? rawList
            .whereType<Map>()
            .map((e) => VendorTeamMember.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <VendorTeamMember>[];
    return VendorTeamSearchData(
      data: list,
      totalRecords: _toInt(json['totalRecords']) ?? 0,
      totalPages: _toInt(json['totalPages']) ?? 1,
      currentPage: _toInt(json['currentPage']) ?? 1,
    );
  }
}

class VendorTeamMember {
  final String id;
  final String vendorId;
  final String teamMember;
  final String firstName;
  final String lastName;
  final String dob;
  final String fatherName;
  final String gender;
  final String roleId;
  final bool faceRegistered;
  final String aadharNo;
  final String? panNo;
  final String mobile;
  final bool isActive;
  final String? photoUrl;
  final String? doj;
  final String? lastWorkingDate;
  final String email;
  final String companyId;
  final int clientId;
  final String createdByRole;
  final String createdById;
  final String createdBy;
  final String createdAt;
  final String updateBy;
  final String updateAt;
  final List<VendorTeamAttachment> attachments;
  final VendorTeamRole? role;
  final VendorTeamVendor? vendor;

  VendorTeamMember({
    required this.id,
    required this.vendorId,
    required this.teamMember,
    required this.firstName,
    required this.lastName,
    required this.dob,
    required this.fatherName,
    required this.gender,
    required this.roleId,
    required this.faceRegistered,
    required this.aadharNo,
    required this.panNo,
    required this.mobile,
    required this.isActive,
    required this.photoUrl,
    required this.doj,
    required this.lastWorkingDate,
    required this.email,
    required this.companyId,
    required this.clientId,
    required this.createdByRole,
    required this.createdById,
    required this.createdBy,
    required this.createdAt,
    required this.updateBy,
    required this.updateAt,
    required this.attachments,
    required this.role,
    required this.vendor,
  });

  String get fullName => '${firstName.trim()} ${lastName.trim()}'.trim();

  factory VendorTeamMember.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'];
    final attachments = rawAttachments is List
        ? rawAttachments
            .whereType<Map>()
            .map((e) => VendorTeamAttachment.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <VendorTeamAttachment>[];

    return VendorTeamMember(
      id: json['id']?.toString() ?? '',
      vendorId: json['vendorId']?.toString() ?? '',
      teamMember: json['teamMember']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      dob: json['dob']?.toString() ?? '',
      fatherName: json['fatherName']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      roleId: json['roleId']?.toString() ?? '',
      faceRegistered: json['faceRegistered'] == true,
      aadharNo: json['aadharNo']?.toString() ?? '',
      panNo: json['panNo']?.toString(),
      mobile: json['mobile']?.toString() ?? '',
      isActive: json['isActive'] == true,
      photoUrl: json['photoUrl']?.toString(),
      doj: json['doj']?.toString(),
      lastWorkingDate: json['lastWorkingDate']?.toString(),
      email: json['email']?.toString() ?? '',
      companyId: json['companyId']?.toString() ?? '',
      clientId: _toInt(json['clientId']) ?? 0,
      createdByRole: json['createdByRole']?.toString() ?? '',
      createdById: json['createdById']?.toString() ?? '',
      createdBy: json['createdBy']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updateBy: json['updateBy']?.toString() ?? '',
      updateAt: json['updateAt']?.toString() ?? '',
      attachments: attachments,
      role: json['role'] is Map<String, dynamic>
          ? VendorTeamRole.fromJson(Map<String, dynamic>.from(json['role']))
          : null,
      vendor: json['vendor'] is Map<String, dynamic>
          ? VendorTeamVendor.fromJson(Map<String, dynamic>.from(json['vendor']))
          : null,
    );
  }
}

class VendorTeamRole {
  final String nameCode;

  VendorTeamRole({required this.nameCode});

  factory VendorTeamRole.fromJson(Map<String, dynamic> json) {
    return VendorTeamRole(
      nameCode: json['nameCode']?.toString() ?? '',
    );
  }
}

class VendorTeamVendor {
  final String id;
  final String nameCode;

  VendorTeamVendor({required this.id, required this.nameCode});

  factory VendorTeamVendor.fromJson(Map<String, dynamic> json) {
    return VendorTeamVendor(
      id: json['id']?.toString() ?? '',
      nameCode: json['nameCode']?.toString() ?? '',
    );
  }
}

class VendorTeamAttachment {
  final String id;
  final String moduleName;
  final String documentType;
  final String? documentNumber;
  final String? description;
  final String attachmentUrl;
  final int clientId;
  final String createdByRole;
  final String createdById;
  final String createdBy;
  final String createdAt;
  final String? updateBy;
  final String? updateAt;
  final String? vendorTeamId;

  VendorTeamAttachment({
    required this.id,
    required this.moduleName,
    required this.documentType,
    required this.documentNumber,
    required this.description,
    required this.attachmentUrl,
    required this.clientId,
    required this.createdByRole,
    required this.createdById,
    required this.createdBy,
    required this.createdAt,
    required this.updateBy,
    required this.updateAt,
    required this.vendorTeamId,
  });

  factory VendorTeamAttachment.fromJson(Map<String, dynamic> json) {
    return VendorTeamAttachment(
      id: json['id']?.toString() ?? '',
      moduleName: json['moduleName']?.toString() ?? '',
      documentType: json['documentType']?.toString() ?? '',
      documentNumber: json['documentNumber']?.toString(),
      description: json['description']?.toString(),
      attachmentUrl: json['attachmentUrl']?.toString() ?? '',
      clientId: _toInt(json['clientId']) ?? 0,
      createdByRole: json['createdByRole']?.toString() ?? '',
      createdById: json['createdById']?.toString() ?? '',
      createdBy: json['createdBy']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updateBy: json['updateBy']?.toString(),
      updateAt: json['updateAt']?.toString(),
      vendorTeamId: json['vendorTeamId']?.toString(),
    );
  }
}

int? _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '');
}

