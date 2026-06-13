class RagSession {
  final int id;
  final String title;
  final int messageCount;
  final List<String> knowledgeBaseNames;
  final String updatedAt;
  final bool isPinned;

  RagSession({
    required this.id,
    required this.title,
    required this.messageCount,
    required this.knowledgeBaseNames,
    required this.updatedAt,
    required this.isPinned,
  });

  factory RagSession.fromJson(Map<String, dynamic> json) {
    return RagSession(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      messageCount: json['messageCount'] ?? 0,
      knowledgeBaseNames: List<String>.from(json['knowledgeBaseNames'] ?? []),
      updatedAt: json['updatedAt'] ?? '',
      isPinned: json['isPinned'] ?? false,
    );
  }
}

class RagMessage {
  final int id;
  final String type;
  final String content;
  final String createdAt;

  RagMessage({
    required this.id,
    required this.type,
    required this.content,
    required this.createdAt,
  });

  factory RagMessage.fromJson(Map<String, dynamic> json) {
    return RagMessage(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      content: json['content'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }
}

class RagSessionDetail {
  final int id;
  final String title;
  final List<dynamic> knowledgeBases;
  final List<RagMessage> messages;
  final String createdAt;
  final String updatedAt;

  RagSessionDetail({
    required this.id,
    required this.title,
    required this.knowledgeBases,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RagSessionDetail.fromJson(Map<String, dynamic> json) {
    return RagSessionDetail(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      knowledgeBases: json['knowledgeBases'] ?? [],
      messages: (json['messages'] as List<dynamic>?)
              ?.map((e) => RagMessage.fromJson(e))
              .toList() ??
          [],
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}
