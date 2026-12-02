class ChatSessionDetailModel {
  final String? status;
  final String? message;
  final ChatSessionDetailData? data;

  ChatSessionDetailModel({
    this.status,
    this.message,
    this.data,
  });

  factory ChatSessionDetailModel.fromJson(Map<String, dynamic> json) {
    return ChatSessionDetailModel(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      data: json['data'] != null
          ? ChatSessionDetailData.fromJson(
              json['data'] is Map ? Map<String, dynamic>.from(json['data']) : {})
          : null,
    );
  }
}

class ChatSessionDetailData {
  final String? id;
  final String? chatId;
  final String? title;
  final List<ChatMessageDetail>? messages;

  ChatSessionDetailData({
    this.id,
    this.chatId,
    this.title,
    this.messages,
  });

  factory ChatSessionDetailData.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'] is Map ? Map<String, dynamic>.from(json['data']) : json;
    final msgList = rawData['messages'] as List?;
    return ChatSessionDetailData(
      id: rawData['id']?.toString(),
      chatId: rawData['chatId']?.toString(),
      title: rawData['title']?.toString(),
      messages: msgList
          ?.map((m) => ChatMessageDetail.fromJson(Map<String, dynamic>.from(m as Map)))
          .toList(),
    );
  }
}

class ChatMessageDetail {
  final String? id;
  final String? query;
  final String? answer;
  final String? createdAt;

  ChatMessageDetail({
    this.id,
    this.query,
    this.answer,
    this.createdAt,
  });

  factory ChatMessageDetail.fromJson(Map<String, dynamic> json) {
    return ChatMessageDetail(
      id: json['id']?.toString(),
      query: json['query']?.toString(),
      answer: json['answer']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }
}
