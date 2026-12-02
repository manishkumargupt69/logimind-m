import '../../../../core/models/user_data.dart';
import '../../../../core/models/financial_year.dart';
import '../../../menu/models/menu_response.dart';

class LoginResponse {
  final String? status;
  final String? message;
  final LoginData? data;
  final String? sessionActionToken;
  final List<ActiveSessionModel>? activeSessions;
  final int? maxSessions;

  LoginResponse({
    this.status,
    this.message,
    this.data,
    this.sessionActionToken,
    this.activeSessions,
    this.maxSessions,
  });

  bool get isSessionLimitReached {
    if (data?.sessionLimitExceeded == true || data?.maxSessionsReached == true) {
      return true;
    }
    if (sessionActionToken != null && sessionActionToken!.isNotEmpty) {
      return true;
    }
    if (activeSessions != null && activeSessions!.isNotEmpty) {
      return true;
    }
    final msg = (message ?? '').toLowerCase();
    if (msg.contains('session limit') ||
        msg.contains('active session') ||
        msg.contains('sessionlimit')) {
      return true;
    }
    return false;
  }

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawData = json['data'];
    final Map<String, dynamic>? dataMap = rawData is Map<String, dynamic>
        ? rawData
        : (rawData is Map ? Map<String, dynamic>.from(rawData) : null);

    // 1. Session Action Token
    String? sessionActionToken = json['sessionActionToken']?.toString();
    if (sessionActionToken == null && dataMap != null) {
      sessionActionToken = dataMap['sessionActionToken']?.toString() ??
          dataMap['actionToken']?.toString();
    }

    // 2. Active Sessions
    dynamic sessionsRaw = json['activeSessions'] ??
        json['sessions'] ??
        (dataMap != null
            ? (dataMap['activeSessions'] ?? dataMap['sessions'])
            : null);
    if (sessionsRaw == null && rawData is List) {
      sessionsRaw = rawData;
    }

    List<ActiveSessionModel>? activeSessions;
    if (sessionsRaw is List) {
      activeSessions = sessionsRaw
          .whereType<Map>()
          .map((item) =>
              ActiveSessionModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    // 3. Max Sessions
    int? maxSessions;
    final dynamic maxRaw = json['maxSessions'] ??
        json['limit'] ??
        json['maxLimit'] ??
        (dataMap != null
            ? (dataMap['maxActiveSessions'] ??
                dataMap['totalActiveSessions'] ??
                dataMap['maxSessions'] ??
                dataMap['limit'] ??
                dataMap['maxLimit'])
            : null);
    if (maxRaw != null) {
      maxSessions = int.tryParse(maxRaw.toString());
    } else if (activeSessions != null && activeSessions.isNotEmpty) {
      maxSessions = activeSessions.length;
    }

    return LoginResponse(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      data: dataMap != null ? LoginData.fromJson(dataMap) : null,
      sessionActionToken: sessionActionToken,
      activeSessions: activeSessions,
      maxSessions: maxSessions,
    );
  }
}

class LoginData {
  final String? token;
  final UserData? userData;
  final List<LanguageData>? languageData;
  final List<FinancialYear>? financialYear;
  final SessionInfo? sessionInfo;
  final List<MenuComponent>? roleComponent;
  final String? sessionActionToken;
  final List<ActiveSessionModel>? activeSessions;
  final bool? maxSessionsReached;
  final bool? sessionLimitExceeded;
  final int? maxActiveSessions;
  final int? totalActiveSessions;

  LoginData({
    this.token,
    this.userData,
    this.languageData,
    this.financialYear,
    this.sessionInfo,
    this.roleComponent,
    this.sessionActionToken,
    this.activeSessions,
    this.maxSessionsReached,
    this.sessionLimitExceeded,
    this.maxActiveSessions,
    this.totalActiveSessions,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    dynamic sessionsRaw = json['activeSessions'] ?? json['sessions'];
    List<ActiveSessionModel>? activeSessions;
    if (sessionsRaw is List) {
      activeSessions = sessionsRaw
          .whereType<Map>()
          .map((item) =>
              ActiveSessionModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    return LoginData(
      token: json['token'],
      userData: json['userData'] != null
          ? UserData.fromJson(json['userData'])
          : null,
      languageData: json['languageData'] != null
          ? (json['languageData'] as List)
              .map((i) => LanguageData.fromJson(i))
              .toList()
          : null,
      financialYear: json['financialYear'] != null
          ? (json['financialYear'] as List)
              .map((i) => FinancialYear.fromJson(i))
              .toList()
          : null,
      sessionInfo: json['sessionInfo'] != null
          ? SessionInfo.fromJson(json['sessionInfo'])
          : null,
      roleComponent: json['roleComponent'] != null
          ? (json['roleComponent'] as List)
              .map((i) => MenuComponent.fromJson(i))
              .toList()
          : null,
      sessionActionToken: json['sessionActionToken']?.toString(),
      activeSessions: activeSessions,
      maxSessionsReached: json['maxSessionsReached'] == true,
      sessionLimitExceeded: json['sessionLimitExceeded'] == true,
      maxActiveSessions: json['maxActiveSessions'] != null
          ? int.tryParse(json['maxActiveSessions'].toString())
          : null,
      totalActiveSessions: json['totalActiveSessions'] != null
          ? int.tryParse(json['totalActiveSessions'].toString())
          : null,
    );
  }
}

class LanguageData {
  final String? code;
  final String? name;
  final String? nativeName;
  final bool? isActive;

  LanguageData({
    this.code,
    this.name,
    this.nativeName,
    this.isActive,
  });

  factory LanguageData.fromJson(Map<String, dynamic> json) {
    return LanguageData(
      code: json['code'],
      name: json['name'],
      nativeName: json['nativeName'],
      isActive: json['isActive'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'nativeName': nativeName,
      'isActive': isActive,
    };
  }
}

class SessionInfo {
  final String? platform;
  final String? loginSource;
  final String? authenticationType;
  final String? expiresAt;

  SessionInfo({
    this.platform,
    this.loginSource,
    this.authenticationType,
    this.expiresAt,
  });

  factory SessionInfo.fromJson(Map<String, dynamic> json) {
    return SessionInfo(
      platform: json['platform'],
      loginSource: json['loginSource'],
      authenticationType: json['authenticationType'],
      expiresAt: json['expiresAt'],
    );
  }
}

class ActiveSessionModel {
  final String id;
  final String platform;
  final String device;
  final String loginSource;
  final String ipAddress;
  final String timestamp;
  final String lastActivityAt;
  final String expiresAt;
  final bool isCurrent;

  ActiveSessionModel({
    required this.id,
    this.platform = 'MOBILE',
    this.device = 'MOBILE',
    this.loginSource = '',
    this.ipAddress = '',
    this.timestamp = '',
    this.lastActivityAt = '',
    this.expiresAt = '',
    this.isCurrent = false,
  });

  factory ActiveSessionModel.fromJson(Map<String, dynamic> json) {
    return ActiveSessionModel(
      id: (json['id'] ?? json['sessionId'] ?? json['_id'] ?? '').toString(),
      platform: (json['platform'] ?? json['device'] ?? 'MOBILE').toString(),
      device: (json['device'] ?? json['platform'] ?? 'MOBILE').toString(),
      loginSource: (json['loginSource'] ?? json['source'] ?? '').toString(),
      ipAddress: (json['ipAddress'] ?? json['ip'] ?? '').toString(),
      timestamp: (json['timestamp'] ?? '').toString(),
      lastActivityAt: (json['lastActivityAt'] ??
              json['lastActivity'] ??
              json['timestamp'] ??
              json['updatedAt'] ??
              json['createdAt'] ??
              '')
          .toString(),
      expiresAt: (json['expiresAt'] ?? '').toString(),
      isCurrent: json['current'] == true || json['isCurrent'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sessionId': id,
      'platform': platform,
      'device': device,
      'loginSource': loginSource,
      'ipAddress': ipAddress,
      'timestamp': timestamp,
      'lastActivityAt': lastActivityAt,
      'expiresAt': expiresAt,
      'current': isCurrent,
    };
  }
}
