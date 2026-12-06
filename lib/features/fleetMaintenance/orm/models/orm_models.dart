import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrmSearchResponse {
  final String? status;
  final String? message;
  final OrmSearchData? data;

  OrmSearchResponse({this.status, this.message, this.data});

  factory OrmSearchResponse.fromJson(Map<String, dynamic> json) {
    return OrmSearchResponse(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      data: json['data'] is Map<String, dynamic>
          ? OrmSearchData.fromJson(Map<String, dynamic>.from(json['data']))
          : null,
    );
  }
}

class OrmSearchData {
  final List<OrmRecord> data;
  final int totalRecords;
  final int totalPages;
  final int currentPage;

  OrmSearchData({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
    required this.currentPage,
  });

  factory OrmSearchData.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final list = rawList is List
        ? rawList
            .whereType<Map>()
            .map((e) => OrmRecord.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <OrmRecord>[];
    return OrmSearchData(
      data: list,
      totalRecords: _toInt(json['totalRecords']) ?? 0,
      totalPages: _toInt(json['totalPages']) ?? 1,
      currentPage: _toInt(json['currentPage']) ?? 1,
    );
  }
}

class OrmRecord {
  final String id;
  final String ormNumber;
  final String ormDate;
  final String? statusId;
  final String? vehicleId;
  final String? tripSheetId;
  final String? tripsheetNo;
  final String? tripId;
  final String? driverId;
  final String? driverName;
  final String? maintenanceSupervisorId;
  final String? maintenanceSupervisorName;
  final String ormCreationDateTime;
  final String? ormTypeId;
  final String? workGroupId;
  final String? ormNatureId;
  final String? ormPlace;
  final double approxAmount;
  final double approvedAmount;
  final String? driverComments;
  final String? fleetSupervisorRemarks;
  final String? maintenanceSupervisorRemarks;
  final String? verifiedDate;
  final String? verificationRemarks;
  final String? verifiedById;
  final String? verifiedBy;
  final bool createTripAdvanceForOrm;
  final String? workItemId;
  final String? gpsLocation;
  final String? nearestCityId;
  final String? companyId;
  final String? branchId;
  final String? hubLocationId;
  final String? ormLocationCityId;
  final String? fleetTrafficId;
  final int? clientId;
  final String? createdByRole;
  final String? createdById;
  final String? createdBy;
  final String createdAt;
  final String? updateBy;
  final String? updateAt;
  final double? latitude;
  final double? longitude;
  final OrmStatus? status;
  final OrmMaintenanceSupervisor? maintenanceSupervisor;
  final OrmNature? ormNature;
  final OrmType? ormType;
  final OrmVehicle? vehicle;
  final OrmWorkGroup? workGroup;

  OrmRecord({
    required this.id,
    required this.ormNumber,
    required this.ormDate,
    this.statusId,
    this.vehicleId,
    this.tripSheetId,
    this.tripsheetNo,
    this.tripId,
    this.driverId,
    this.driverName,
    this.maintenanceSupervisorId,
    this.maintenanceSupervisorName,
    required this.ormCreationDateTime,
    this.ormTypeId,
    this.workGroupId,
    this.ormNatureId,
    this.ormPlace,
    required this.approxAmount,
    required this.approvedAmount,
    this.driverComments,
    this.fleetSupervisorRemarks,
    this.maintenanceSupervisorRemarks,
    this.verifiedDate,
    this.verificationRemarks,
    this.verifiedById,
    this.verifiedBy,
    required this.createTripAdvanceForOrm,
    this.workItemId,
    this.gpsLocation,
    this.nearestCityId,
    this.companyId,
    this.branchId,
    this.hubLocationId,
    this.ormLocationCityId,
    this.fleetTrafficId,
    this.clientId,
    this.createdByRole,
    this.createdById,
    this.createdBy,
    required this.createdAt,
    this.updateBy,
    this.updateAt,
    this.latitude,
    this.longitude,
    this.status,
    this.maintenanceSupervisor,
    this.ormNature,
    this.ormType,
    this.vehicle,
    this.workGroup,
  });

  String get formattedOrmDate {
    if (ormDate.isEmpty) return '';
    try {
      final normalized = ormDate.contains(' ') && !ormDate.contains('T')
          ? ormDate.replaceFirst(' ', 'T')
          : ormDate;
      final parsed = DateTime.parse(normalized);
      return DateFormat('dd/MM/yyyy').format(parsed);
    } catch (_) {
      return ormDate;
    }
  }

  String get supervisorDisplayName =>
      maintenanceSupervisorName ??
      maintenanceSupervisor?.nameCode ??
      'No Supervisor';

  String get titleDisplayName =>
      (driverName != null && driverName!.isNotEmpty)
          ? driverName!
          : supervisorDisplayName;

  factory OrmRecord.fromJson(Map<String, dynamic> json) {
    return OrmRecord(
      id: json['id']?.toString() ?? '',
      ormNumber: json['ormNumber']?.toString() ?? '',
      ormDate: json['ormDate']?.toString() ?? '',
      statusId: json['statusId']?.toString(),
      vehicleId: json['vehicleId']?.toString(),
      tripSheetId: json['tripSheetId']?.toString(),
      tripsheetNo: json['tripsheetNo']?.toString(),
      tripId: json['tripId']?.toString(),
      driverId: json['driverId']?.toString(),
      driverName: json['driverName']?.toString(),
      maintenanceSupervisorId: json['maintenanceSupervisorId']?.toString(),
      maintenanceSupervisorName: json['maintenanceSupervisorName']?.toString(),
      ormCreationDateTime: json['ormCreationDateTime']?.toString() ?? '',
      ormTypeId: json['ormTypeId']?.toString(),
      workGroupId: json['workGroupId']?.toString(),
      ormNatureId: json['ormNatureId']?.toString(),
      ormPlace: json['ormPlace']?.toString(),
      approxAmount: _toDouble(json['approxAmount']) ?? 0.0,
      approvedAmount: _toDouble(json['approvedAmount']) ?? 0.0,
      driverComments: json['driverComments']?.toString(),
      fleetSupervisorRemarks: json['fleetSupervisorRemarks']?.toString(),
      maintenanceSupervisorRemarks:
          json['maintenanceSupervisorRemarks']?.toString(),
      verifiedDate: json['verifiedDate']?.toString(),
      verificationRemarks: json['verificationRemarks']?.toString(),
      verifiedById: json['verifiedById']?.toString(),
      verifiedBy: json['verifiedBy']?.toString(),
      createTripAdvanceForOrm: json['createTripAdvanceForOrm'] == true,
      workItemId: json['workItemId']?.toString(),
      gpsLocation: json['gpsLocation']?.toString(),
      nearestCityId: json['nearestCityId']?.toString(),
      companyId: json['companyId']?.toString(),
      branchId: json['branchId']?.toString(),
      hubLocationId: json['hubLocationId']?.toString(),
      ormLocationCityId: json['ormLocationCityId']?.toString(),
      fleetTrafficId: json['fleetTrafficId']?.toString(),
      clientId: _toInt(json['clientId']),
      createdByRole: json['createdByRole']?.toString(),
      createdById: json['createdById']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdAt: json['createdAt']?.toString() ?? '',
      updateBy: json['updateBy']?.toString(),
      updateAt: json['updateAt']?.toString(),
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      status: json['status'] is Map
          ? OrmStatus.fromJson(Map<String, dynamic>.from(json['status']))
          : null,
      maintenanceSupervisor: json['maintenanceSupervisor'] is Map
          ? OrmMaintenanceSupervisor.fromJson(
              Map<String, dynamic>.from(json['maintenanceSupervisor']))
          : null,
      ormNature: json['ormNature'] is Map
          ? OrmNature.fromJson(Map<String, dynamic>.from(json['ormNature']))
          : null,
      ormType: json['ormType'] is Map
          ? OrmType.fromJson(Map<String, dynamic>.from(json['ormType']))
          : null,
      vehicle: json['vehicle'] is Map
          ? OrmVehicle.fromJson(Map<String, dynamic>.from(json['vehicle']))
          : null,
      workGroup: json['workGroup'] is Map
          ? OrmWorkGroup.fromJson(Map<String, dynamic>.from(json['workGroup']))
          : null,
    );
  }
}

class OrmStatus {
  final String? codeValue;
  OrmStatus({this.codeValue});
  factory OrmStatus.fromJson(Map<String, dynamic> json) =>
      OrmStatus(codeValue: json['codeValue']?.toString());
}

class OrmMaintenanceSupervisor {
  final String? nameCode;
  OrmMaintenanceSupervisor({this.nameCode});
  factory OrmMaintenanceSupervisor.fromJson(Map<String, dynamic> json) =>
      OrmMaintenanceSupervisor(nameCode: json['nameCode']?.toString());
}

class OrmNature {
  final String? codeValue;
  OrmNature({this.codeValue});
  factory OrmNature.fromJson(Map<String, dynamic> json) =>
      OrmNature(codeValue: json['codeValue']?.toString());
}

class OrmType {
  final String? codeValue;
  OrmType({this.codeValue});
  factory OrmType.fromJson(Map<String, dynamic> json) =>
      OrmType(codeValue: json['codeValue']?.toString());
}

class OrmVehicle {
  final String id;
  final String vehicleNumber;
  final String? ownershipType;
  final double? capacityRcTon;
  final String? chassisNumber;
  final String? engineNumber;
  final String? emissionStandard;

  OrmVehicle({
    required this.id,
    required this.vehicleNumber,
    this.ownershipType,
    this.capacityRcTon,
    this.chassisNumber,
    this.engineNumber,
    this.emissionStandard,
  });

  factory OrmVehicle.fromJson(Map<String, dynamic> json) {
    return OrmVehicle(
      id: json['id']?.toString() ?? '',
      vehicleNumber: json['vehicleNumber']?.toString() ?? '',
      ownershipType: json['ownershipType']?.toString(),
      capacityRcTon: _toDouble(json['capacityRcTon']),
      chassisNumber: json['chassisNumber']?.toString(),
      engineNumber: json['engineNumber']?.toString(),
      emissionStandard: json['emissionStandard']?.toString(),
    );
  }
}

class OrmWorkGroup {
  final OrmWorkSubGroup? itemWorkSubGroup;
  final String? nameCode;
  final String? itemGroupName;
  OrmWorkGroup({this.itemWorkSubGroup, this.nameCode, this.itemGroupName});
  factory OrmWorkGroup.fromJson(Map<String, dynamic> json) => OrmWorkGroup(
        itemWorkSubGroup: json['itemWorkSubGroup'] is Map
            ? OrmWorkSubGroup.fromJson(
                Map<String, dynamic>.from(json['itemWorkSubGroup']))
            : null,
        nameCode: json['nameCode']?.toString(),
        itemGroupName: json['itemGroupName']?.toString(),
      );
}

class OrmWorkSubGroup {
  final String? codeValue;
  OrmWorkSubGroup({this.codeValue});
  factory OrmWorkSubGroup.fromJson(Map<String, dynamic> json) =>
      OrmWorkSubGroup(codeValue: json['codeValue']?.toString());
}

// ==========================================
// FORM PART ITEM MODEL
// ==========================================

class FormPartItem {
  final String uid;
  final String itemGroupId;
  final String itemSubGroupId;
  final String itemId;

  final String itemGroupLabel;
  final String itemSubGroupLabel;
  final String itemLabel;
  final int qty;
  final bool oldPartsRequired;
  bool get oldPartsReturnRequired => oldPartsRequired;

  // Source Type ('STORE' or 'MARKET')
  final String sourceType;

  // Store fields
  final String? locationId;
  final String? locationName;
  final String? storeId;
  final String? storeName;
  final String? stockStatusId;
  final String? stockStatusName;
  final String? inventoryStatusId;
  final String? inventoryStatusName;
  final num availableQty;
  final num issueQty;

  // Market fields
  final num unitRate;
  final num taxableAmount;
  final num gstPercentage;
  final num gstAmount;
  final num totalAmount;

  FormPartItem({
    required this.itemGroupId,
    required this.itemSubGroupId,
    required this.itemId,
    required this.itemGroupLabel,
    required this.itemSubGroupLabel,
    required this.itemLabel,
    required this.qty,
    required this.oldPartsRequired,
    this.sourceType = 'STORE',
    this.locationId,
    this.locationName,
    this.storeId,
    this.storeName,
    this.stockStatusId,
    this.stockStatusName,
    this.inventoryStatusId,
    this.inventoryStatusName,
    this.availableQty = 0,
    this.issueQty = 0,
    this.unitRate = 0,
    this.taxableAmount = 0,
    this.gstPercentage = 0,
    this.gstAmount = 0,
    this.totalAmount = 0,
  }) : uid = UniqueKey().toString();

  factory FormPartItem.fromJson(Map<String, dynamic> p) {
    final isOldRequired =
        p['oldPartsReturnRequired'] == true || p['oldPartsRequired'] == true;
    final locObj = p['location'] is Map ? p['location'] : null;
    final storeObj = p['store'] is Map ? p['store'] : null;
    final stockObj = p['stockStatus'] is Map ? p['stockStatus'] : null;
    final invObj = p['inventoryStatus'] is Map ? p['inventoryStatus'] : null;

    return FormPartItem(
      itemGroupId: p['itemGroup']?['id']?.toString() ??
          p['itemGroupId']?.toString() ??
          '',
      itemSubGroupId: p['itemSubGroup']?['id']?.toString() ??
          p['itemSubGroupId']?.toString() ??
          '',
      itemId: p['item']?['id']?.toString() ?? p['itemId']?.toString() ?? '',
      itemGroupLabel: p['itemGroup']?['nameCode']?.toString() ?? '',
      itemSubGroupLabel: p['itemSubGroup']?['nameCode']?.toString() ?? '',
      itemLabel: p['item']?['nameCode']?.toString() ?? '',
      qty: int.tryParse(p['qty']?.toString() ?? '1') ?? 1,
      oldPartsRequired: isOldRequired,
      sourceType: (p['sourceType']?.toString() ?? 'STORE').toUpperCase(),
      locationId: p['locationId']?.toString(),
      locationName: locObj?['nameCode']?.toString() ??
          locObj?['branchName']?.toString(),
      storeId: p['storeId']?.toString(),
      storeName: storeObj?['storeName']?.toString(),
      stockStatusId: p['stockStatusId']?.toString(),
      stockStatusName:
          stockObj?['nameCode']?.toString() ?? stockObj?['status']?.toString(),
      inventoryStatusId: p['inventoryStatusId']?.toString(),
      inventoryStatusName:
          invObj?['nameCode']?.toString() ?? invObj?['status']?.toString(),
      availableQty: num.tryParse(p['availableQty']?.toString() ?? '0') ?? 0,
      issueQty: num.tryParse(p['issueQty']?.toString() ?? '0') ?? 0,
      unitRate: num.tryParse(p['unitRate']?.toString() ?? '0') ?? 0,
      taxableAmount: num.tryParse(p['taxableAmount']?.toString() ?? '0') ?? 0,
      gstPercentage: num.tryParse(p['gstPercentage']?.toString() ?? '0') ?? 0,
      gstAmount: num.tryParse(p['gstAmount']?.toString() ?? '0') ?? 0,
      totalAmount: num.tryParse(p['totalAmount']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toPayloadJson() {
    final isStore = sourceType == 'STORE';
    final isMarket = sourceType == 'MARKET';
    return {
      'sourceType': sourceType,
      'itemGroupId': itemGroupId,
      'itemSubGroupId': itemSubGroupId,
      'itemId': itemId,
      'qty': qty,
      'availableQty': isStore ? availableQty : 0,
      'issueQty': 0,
      'unitRate': isMarket ? unitRate : 0,
      'taxableAmount': isMarket ? taxableAmount : 0,
      'gstPercentage': isMarket ? gstPercentage : 0,
      'gstAmount': isMarket ? gstAmount : 0,
      'totalAmount': isMarket ? totalAmount : 0,
      'oldPartsReturnRequired': oldPartsRequired,
      'locationId': isStore ? locationId : null,
      'storeId': isStore ? storeId : null,
      'stockStatusId': isStore ? stockStatusId : null,
      'inventoryStatusId': isStore ? inventoryStatusId : null,
    };
  }
}

// ==========================================
// DATA MODELS FOR ORM REMARKS
// ==========================================

class OrmRemarkItem {
  final String id;
  final String ormId;
  final String remark;
  final String? previousRemark;
  final String? createdById;
  final String? createdBy;
  final String? createdByRole;
  final String createdAt;
  final int? clientId;
  final String? companyId;
  final String? branchId;
  final List<OrmRemarkAttachment> attachments;

  OrmRemarkItem({
    required this.id,
    required this.ormId,
    required this.remark,
    this.previousRemark,
    this.createdById,
    this.createdBy,
    this.createdByRole,
    required this.createdAt,
    this.clientId,
    this.companyId,
    this.branchId,
    this.attachments = const [],
  });

  OrmRemarkItem copyWith({
    String? id,
    String? ormId,
    String? remark,
    String? previousRemark,
    String? createdById,
    String? createdBy,
    String? createdByRole,
    String? createdAt,
    int? clientId,
    String? companyId,
    String? branchId,
    List<OrmRemarkAttachment>? attachments,
  }) {
    return OrmRemarkItem(
      id: id ?? this.id,
      ormId: ormId ?? this.ormId,
      remark: remark ?? this.remark,
      previousRemark: previousRemark ?? this.previousRemark,
      createdById: createdById ?? this.createdById,
      createdBy: createdBy ?? this.createdBy,
      createdByRole: createdByRole ?? this.createdByRole,
      createdAt: createdAt ?? this.createdAt,
      clientId: clientId ?? this.clientId,
      companyId: companyId ?? this.companyId,
      branchId: branchId ?? this.branchId,
      attachments: attachments ?? this.attachments,
    );
  }

  bool get isVoiceNote {
    final lower = remark.toLowerCase();
    if (lower.contains('voice_note') ||
        lower.contains('voice note') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.mp3') ||
        lower.endsWith('.wav') ||
        lower.endsWith('.m4a') ||
        lower.endsWith('.aac') ||
        lower.endsWith('.ogg')) {
      return true;
    }
    return attachments.any((att) => att.isAudio);
  }

  bool get isPlaceholderRemark {
    final trimmed = remark.trim();
    if (trimmed.isEmpty) return true;
    final lower = trimmed.toLowerCase();
    if (lower == 'attached document(s)' ||
        lower == 'attached file(s)' ||
        lower == 'attachment' ||
        lower == 'photo' ||
        lower == 'image' ||
        lower == 'voice note' ||
        lower.startsWith('attached document') ||
        lower.startsWith('attached file')) {
      return true;
    }
    if (_isFileName(trimmed)) return true;
    for (final att in attachments) {
      if (att.documentNumber != null &&
          att.documentNumber!.trim().toLowerCase() == lower) {
        return true;
      }
      if (att.description != null &&
          att.description!.trim().toLowerCase() == lower) {
        return true;
      }
      if (att.attachmentUrl != null &&
          att.attachmentUrl!.split('/').last.toLowerCase() == lower) {
        return true;
      }
      if (att.localFilePath != null &&
          att.localFilePath!
                  .split(Platform.pathSeparator)
                  .last
                  .toLowerCase() ==
              lower) {
        return true;
      }
    }
    return false;
  }

  static bool _isFileName(String text) {
    final clean = text.trim().toLowerCase();
    if (clean.isEmpty) return false;
    const extensions = [
      '.jpg', '.jpeg', '.png', '.webp', '.gif', '.bmp',
      '.pdf', '.doc', '.docx', '.xls', '.xlsx',
      '.mp4', '.mov', '.avi', '.mkv',
      '.webm', '.mp3', '.wav', '.aac', '.m4a', '.ogg'
    ];
    for (final ext in extensions) {
      if (clean.endsWith(ext)) return true;
    }
    return clean.startsWith('scaled_') ||
        clean.startsWith('image_picker_') ||
        clean.startsWith('img_') ||
        clean.startsWith('vid_') ||
        clean.startsWith('pxl_') ||
        clean.startsWith('voice_note_') ||
        clean.startsWith('ormbill_') ||
        clean.startsWith('bill-');
  }

  factory OrmRemarkItem.fromJson(Map<String, dynamic> json) {
    dynamic rawAttachments = json['attachments'] ??
        json['attachment'] ??
        json['files'] ??
        json['documents'] ??
        json['ormAttachments'];

    if (rawAttachments is String && rawAttachments.trim().startsWith('[')) {
      try {
        rawAttachments = jsonDecode(rawAttachments);
      } catch (_) {}
    }

    final attList = rawAttachments is List
        ? rawAttachments
            .whereType<Map>()
            .map((e) =>
                OrmRemarkAttachment.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : (rawAttachments is Map
            ? [
                OrmRemarkAttachment.fromJson(
                    Map<String, dynamic>.from(rawAttachments))
              ]
            : <OrmRemarkAttachment>[]);

    if (attList.isEmpty) {
      final directUrl = json['signedUrl'] ??
          json['signed_url'] ??
          json['attachmentUrl'] ??
          json['attachment_url'] ??
          json['fileUrl'] ??
          json['filePath'];
      if (directUrl != null && directUrl.toString().isNotEmpty) {
        attList.add(
          OrmRemarkAttachment(
            id: json['attachmentId']?.toString() ??
                json['id']?.toString() ??
                '',
            moduleName: json['moduleName']?.toString() ?? 'ORM',
            documentType: json['documentType']?.toString() ?? 'Attachment',
            documentNumber: json['documentNumber']?.toString() ??
                json['fileName']?.toString(),
            description: json['description']?.toString(),
            attachmentUrl: json['attachmentUrl']?.toString() ??
                json['attachment_url']?.toString(),
            signedUrl: json['signedUrl']?.toString() ??
                json['signed_url']?.toString() ??
                directUrl.toString(),
          ),
        );
      }
    }

    return OrmRemarkItem(
      id: json['id']?.toString() ?? '',
      ormId: json['ormId']?.toString() ?? '',
      remark: json['remark']?.toString() ?? '',
      previousRemark: json['previousRemark']?.toString(),
      createdById: json['createdById']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdByRole: json['createdByRole']?.toString(),
      createdAt: json['createdAt']?.toString() ?? '',
      clientId: _toInt(json['clientId']),
      companyId: json['companyId']?.toString(),
      branchId: json['branchId']?.toString(),
      attachments: attList,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ormId': ormId,
        'remark': remark,
        'previousRemark': previousRemark,
        'createdById': createdById,
        'createdBy': createdBy,
        'createdByRole': createdByRole,
        'createdAt': createdAt,
        'clientId': clientId,
        'companyId': companyId,
        'branchId': branchId,
        'attachments': attachments.map((e) => e.toJson()).toList(),
      };
}

class OrmRemarkAttachment {
  final String id;
  final String? moduleName;
  final String? documentType;
  final String? documentNumber;
  final String? description;
  final String? attachmentUrl;
  final String? signedUrl;
  final String? localFilePath;

  OrmRemarkAttachment({
    required this.id,
    this.moduleName,
    this.documentType,
    this.documentNumber,
    this.description,
    this.attachmentUrl,
    this.signedUrl,
    this.localFilePath,
  });

  factory OrmRemarkAttachment.fromJson(Map<String, dynamic> json) {
    return OrmRemarkAttachment(
      id: json['id']?.toString() ?? '',
      moduleName: json['moduleName']?.toString(),
      documentType:
          json['documentType']?.toString() ?? json['docType']?.toString(),
      documentNumber: json['documentNumber']?.toString() ??
          json['docNumber']?.toString() ??
          json['fileName']?.toString(),
      description: json['description']?.toString() ?? json['desc']?.toString(),
      attachmentUrl: json['attachmentUrl']?.toString() ??
          json['attachment_url']?.toString() ??
          json['fileUrl']?.toString(),
      signedUrl: json['signedUrl']?.toString() ??
          json['signed_url']?.toString() ??
          json['url']?.toString(),
      localFilePath: json['localFilePath']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'moduleName': moduleName,
        'documentType': documentType,
        'documentNumber': documentNumber,
        'description': description,
        'attachmentUrl': attachmentUrl,
        'signedUrl': signedUrl,
        'localFilePath': localFilePath,
      };

  bool get isAudio {
    final docType = (documentType ?? '').toLowerCase();
    if (docType.contains('audio') ||
        docType.contains('voice') ||
        docType.contains('sound')) {
      return true;
    }
    final target =
        '${signedUrl ?? ''} ${attachmentUrl ?? ''} ${localFilePath ?? ''} ${documentNumber ?? ''} ${description ?? ''}'
            .toLowerCase();
    return target.contains('.webm') ||
        target.contains('.mp3') ||
        target.contains('.wav') ||
        target.contains('.m4a') ||
        target.contains('.aac') ||
        target.contains('.ogg') ||
        target.contains('.opus') ||
        target.contains('.amr') ||
        target.contains('voice_note') ||
        target.contains('voice note');
  }

  bool get isImage {
    if (isAudio) return false;
    final docType = (documentType ?? '').toLowerCase();
    if (docType.contains('image') ||
        docType.contains('photo') ||
        docType.contains('picture')) {
      return true;
    }
    final target =
        '${signedUrl ?? ''} ${attachmentUrl ?? ''} ${localFilePath ?? ''} ${documentNumber ?? ''} ${description ?? ''}'
            .toLowerCase();
    if (target.contains('.pdf') ||
        target.contains('.doc') ||
        target.contains('.xls') ||
        target.contains('.txt')) {
      return false;
    }
    return target.contains('.jpg') ||
        target.contains('.jpeg') ||
        target.contains('.png') ||
        target.contains('.webp') ||
        target.contains('.gif') ||
        target.contains('.bmp') ||
        target.contains('image');
  }

  String get effectiveUrl {
    if (signedUrl != null &&
        signedUrl!.isNotEmpty &&
        signedUrl!.startsWith('http')) {
      return signedUrl!;
    }
    if (attachmentUrl != null && attachmentUrl!.startsWith('http')) {
      return attachmentUrl!;
    }
    return '';
  }

  String get displaySubtitle {
    if (documentNumber != null && documentNumber!.isNotEmpty) {
      return documentNumber!;
    }
    if (description != null && description!.isNotEmpty) {
      return description!;
    }
    if (attachmentUrl != null && attachmentUrl!.isNotEmpty) {
      return attachmentUrl!.split('/').last;
    }
    return '';
  }
}

int? _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '');
}

double? _toDouble(dynamic v) {
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '');
}