/// Strongly-typed Domain Model for Support Tickets.
/// Fully backward compatible with legacy Map&lt;String, dynamic&gt; access.
class TicketModel {
  final String id;
  final String? ticketNumber;
  final String? type;
  final String? typeSummary;
  final String? typeDetails;
  final String? remarks;
  final String? appUrl;
  final String? referenceNumber;
  final String? createdAt;
  final String? dueDate;
  final String? createdById;
  final String? assignedToId;
  final String? departmentId;
  final String? applicationId;
  final String? appEnvironmentId;
  final String? priorityId;
  final String? severityId;
  final String? statusId;

  // Relations
  final dynamic status;
  final dynamic priority;
  final dynamic severity;
  final dynamic application;
  final dynamic appEnvironment;
  final dynamic department;
  final dynamic process;
  final dynamic subProcess;
  final dynamic reportedBy;
  final dynamic assignedTo;
  final dynamic resolvedBy;
  final List<dynamic> attachments;
  final List<dynamic> history;

  /// Holds the complete original response map for fallback and 100% backward-compatibility.
  final Map<String, dynamic> rawJson;

  const TicketModel({
    required this.id,
    this.ticketNumber,
    this.type,
    this.typeSummary,
    this.typeDetails,
    this.remarks,
    this.appUrl,
    this.referenceNumber,
    this.createdAt,
    this.dueDate,
    this.createdById,
    this.assignedToId,
    this.departmentId,
    this.applicationId,
    this.appEnvironmentId,
    this.priorityId,
    this.severityId,
    this.statusId,
    this.status,
    this.priority,
    this.severity,
    this.application,
    this.appEnvironment,
    this.department,
    this.process,
    this.subProcess,
    this.reportedBy,
    this.assignedTo,
    this.resolvedBy,
    this.attachments = const [],
    this.history = const [],
    this.rawJson = const {},
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['id']?.toString() ?? '',
      ticketNumber: json['ticketNumber']?.toString() ?? json['ticketNo']?.toString(),
      type: json['type']?.toString(),
      typeSummary: json['typeSummary']?.toString(),
      typeDetails: json['typeDetails']?.toString(),
      remarks: json['remarks']?.toString(),
      appUrl: json['appUrl']?.toString(),
      referenceNumber: json['referenceNumber']?.toString(),
      createdAt: json['createdAt']?.toString(),
      dueDate: json['dueDate']?.toString(),
      createdById: json['createdById']?.toString(),
      assignedToId: json['assignedToId']?.toString(),
      departmentId: json['departmentId']?.toString(),
      applicationId: json['applicationId']?.toString(),
      appEnvironmentId: json['appEnvironmentId']?.toString(),
      priorityId: json['priorityId']?.toString(),
      severityId: json['severityId']?.toString(),
      statusId: json['statusId']?.toString(),
      status: json['status'],
      priority: json['priority'],
      severity: json['severity'],
      application: json['application'],
      appEnvironment: json['appEnvironment'],
      department: json['department'],
      process: json['process'],
      subProcess: json['subProcess'],
      reportedBy: json['reportedBy'],
      assignedTo: json['assignedTo'],
      resolvedBy: json['resolvedBy'],
      attachments: json['attachments'] is List ? (json['attachments'] as List) : const [],
      history: json['history'] is List ? (json['history'] as List) : const [],
      rawJson: json,
    );
  }

  /// Backward-compatibility index operator: lets widgets use ticket['field'] directly.
  dynamic operator [](String key) {
    switch (key) {
      case 'id':
        return id;
      case 'ticketNumber':
      case 'ticketNo':
        return ticketNumber ?? rawJson['ticketNumber'] ?? rawJson['ticketNo'];
      case 'type':
        return type ?? rawJson['type'];
      case 'typeSummary':
        return typeSummary ?? rawJson['typeSummary'];
      case 'typeDetails':
        return typeDetails ?? rawJson['typeDetails'];
      case 'remarks':
        return remarks ?? rawJson['remarks'];
      case 'appUrl':
        return appUrl ?? rawJson['appUrl'];
      case 'referenceNumber':
        return referenceNumber ?? rawJson['referenceNumber'];
      case 'createdAt':
        return createdAt ?? rawJson['createdAt'];
      case 'dueDate':
        return dueDate ?? rawJson['dueDate'];
      case 'createdById':
        return createdById ?? rawJson['createdById'];
      case 'assignedToId':
        return assignedToId ?? rawJson['assignedToId'];
      case 'departmentId':
        return departmentId ?? rawJson['departmentId'];
      case 'applicationId':
        return applicationId ?? rawJson['applicationId'];
      case 'appEnvironmentId':
        return appEnvironmentId ?? rawJson['appEnvironmentId'];
      case 'priorityId':
        return priorityId ?? rawJson['priorityId'];
      case 'severityId':
        return severityId ?? rawJson['severityId'];
      case 'statusId':
        return statusId ?? rawJson['statusId'];
      case 'status':
        return status ?? rawJson['status'];
      case 'priority':
        return priority ?? rawJson['priority'];
      case 'severity':
        return severity ?? rawJson['severity'];
      case 'application':
        return application ?? rawJson['application'];
      case 'appEnvironment':
        return appEnvironment ?? rawJson['appEnvironment'];
      case 'department':
        return department ?? rawJson['department'];
      case 'process':
        return process ?? rawJson['process'];
      case 'subProcess':
        return subProcess ?? rawJson['subProcess'];
      case 'reportedBy':
        return reportedBy ?? rawJson['reportedBy'];
      case 'assignedTo':
        return assignedTo ?? rawJson['assignedTo'];
      case 'resolvedBy':
        return resolvedBy ?? rawJson['resolvedBy'];
      case 'attachments':
        return attachments.isNotEmpty ? attachments : (rawJson['attachments'] ?? const []);
      case 'history':
        return history.isNotEmpty ? history : (rawJson['history'] ?? const []);
      default:
        return rawJson[key];
    }
  }

  /// Returns the underlying raw map for seamless backward compatibility.
  Map<String, dynamic> toJson() => rawJson.isNotEmpty ? rawJson : {
    'id': id,
    'ticketNumber': ticketNumber,
    'type': type,
    'typeSummary': typeSummary,
    'typeDetails': typeDetails,
    'remarks': remarks,
    'appUrl': appUrl,
    'referenceNumber': referenceNumber,
    'createdAt': createdAt,
    'dueDate': dueDate,
    'createdById': createdById,
    'assignedToId': assignedToId,
    'departmentId': departmentId,
    'applicationId': applicationId,
    'appEnvironmentId': appEnvironmentId,
    'priorityId': priorityId,
    'severityId': severityId,
    'statusId': statusId,
    'status': status,
    'priority': priority,
    'severity': severity,
    'application': application,
    'appEnvironment': appEnvironment,
    'department': department,
    'process': process,
    'subProcess': subProcess,
    'reportedBy': reportedBy,
    'assignedTo': assignedTo,
    'resolvedBy': resolvedBy,
    'attachments': attachments,
    'history': history,
  };

  // Helper convenience getters
  String get statusName {
    if (status is Map) return status['codeValue']?.toString() ?? 'N/A';
    return status?.toString() ?? 'N/A';
  }

  String get priorityName {
    if (priority is Map) return priority['codeValue']?.toString() ?? 'N/A';
    return priority?.toString() ?? 'N/A';
  }

  String get severityName {
    if (severity is Map) return severity['codeValue']?.toString() ?? 'N/A';
    return severity?.toString() ?? 'N/A';
  }

  String get appName {
    if (application is Map) return application['applicationName']?.toString() ?? 'N/A';
    return application?.toString() ?? 'N/A';
  }

  String get envName {
    if (appEnvironment is Map) return appEnvironment['codeValue']?.toString() ?? 'N/A';
    return appEnvironment?.toString() ?? 'N/A';
  }

  String get departmentName {
    if (department is Map) return department['nameCode']?.toString() ?? 'N/A';
    return department?.toString() ?? 'N/A';
  }

  String get assignedToName {
    if (assignedTo is Map) return assignedTo['nameCode']?.toString() ?? 'N/A';
    return assignedTo?.toString() ?? 'N/A';
  }

  String get reportedByName {
    if (reportedBy is Map) return reportedBy['nameCode']?.toString() ?? 'N/A';
    return reportedBy?.toString() ?? 'N/A';
  }
}
