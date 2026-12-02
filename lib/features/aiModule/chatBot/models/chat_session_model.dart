class ChatSessionModel {
  String? status;
  String? message;
  ChatSessionData? data;

  ChatSessionModel({this.status, this.message, this.data});

  ChatSessionModel.fromJson(Map<String, dynamic> json) {
    status = json['status']?.toString();
    message = json['message']?.toString();
    data = json['data'] != null ? ChatSessionData.fromJson(json['data']) : null;
  }
}

class ChatSessionData {
  List<SessionItem>? data;
  int? totalRecords;
  int? totalPages;
  int? currentPage;

  ChatSessionData({this.data, this.totalRecords, this.totalPages, this.currentPage});

  ChatSessionData.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <SessionItem>[];
      json['data'].forEach((v) {
        data!.add(SessionItem.fromJson(v));
      });
    }
    totalRecords = json['totalRecords'];
    totalPages = json['totalPages'];
    currentPage = json['currentPage'];
  }
}

class SessionItem {
  String? id;
  String? chatId;
  String? title;
  String? createdAt;

  SessionItem({
    this.id,
    this.chatId,
    this.title,
    this.createdAt,
  });

  SessionItem.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    chatId = json['chatId']?.toString();
    title = json['title']?.toString();
    createdAt = json['createdAt']?.toString();
  }
}
