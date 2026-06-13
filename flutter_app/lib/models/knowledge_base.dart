class KbDoc {
  final String id;
  final String name;
  final String category;
  final String status;
  final String vectorStatus;
  final String originalFilename;
  final int fileSize;
  final String contentType;
  final String uploadedAt;
  final String lastAccessedAt;
  final int accessCount;
  final int questionCount;
  final String vectorError;
  final int chunkCount;

  KbDoc({
    required this.id,
    required this.name,
    required this.category,
    required this.status,
    required this.vectorStatus,
    required this.originalFilename,
    required this.fileSize,
    required this.contentType,
    required this.uploadedAt,
    required this.lastAccessedAt,
    required this.accessCount,
    required this.questionCount,
    required this.vectorError,
    required this.chunkCount,
  });

  factory KbDoc.fromJson(Map<String, dynamic> json) {
    return KbDoc(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      status: json['status'] ?? '',
      vectorStatus: json['vectorStatus'] ?? '',
      originalFilename: json['originalFilename'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      contentType: json['contentType'] ?? '',
      uploadedAt: json['uploadedAt'] ?? '',
      lastAccessedAt: json['lastAccessedAt'] ?? '',
      accessCount: json['accessCount'] ?? 0,
      questionCount: json['questionCount'] ?? 0,
      vectorError: json['vectorError'] ?? '',
      chunkCount: json['chunkCount'] ?? 0,
    );
  }
}

class KnowledgeBaseItem {
  final int id;
  final String name;
  final String category;
  final String originalFilename;
  final int fileSize;
  final String contentType;
  final String uploadedAt;
  final String lastAccessedAt;
  final int accessCount;
  final int questionCount;
  final String vectorStatus;
  final String vectorError;
  final int chunkCount;

  KnowledgeBaseItem({
    required this.id,
    required this.name,
    required this.category,
    required this.originalFilename,
    required this.fileSize,
    required this.contentType,
    required this.uploadedAt,
    required this.lastAccessedAt,
    required this.accessCount,
    required this.questionCount,
    required this.vectorStatus,
    required this.vectorError,
    required this.chunkCount,
  });

  factory KnowledgeBaseItem.fromJson(Map<String, dynamic> json) {
    return KnowledgeBaseItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      originalFilename: json['originalFilename'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      contentType: json['contentType'] ?? '',
      uploadedAt: json['uploadedAt'] ?? '',
      lastAccessedAt: json['lastAccessedAt'] ?? '',
      accessCount: json['accessCount'] ?? 0,
      questionCount: json['questionCount'] ?? 0,
      vectorStatus: json['vectorStatus'] ?? '',
      vectorError: json['vectorError'] ?? '',
      chunkCount: json['chunkCount'] ?? 0,
    );
  }
}

class KnowledgeBaseStats {
  final int totalCount;
  final int totalQuestionCount;
  final int totalAccessCount;
  final int completedCount;
  final int processingCount;

  KnowledgeBaseStats({
    required this.totalCount,
    required this.totalQuestionCount,
    required this.totalAccessCount,
    required this.completedCount,
    required this.processingCount,
  });

  factory KnowledgeBaseStats.fromJson(Map<String, dynamic> json) {
    return KnowledgeBaseStats(
      totalCount: json['totalCount'] ?? 0,
      totalQuestionCount: json['totalQuestionCount'] ?? 0,
      totalAccessCount: json['totalAccessCount'] ?? 0,
      completedCount: json['completedCount'] ?? 0,
      processingCount: json['processingCount'] ?? 0,
    );
  }
}
