class Resume {
  final int id;
  final String filename;
  final int fileSize;
  final String uploadedAt;
  final int accessCount;
  final int latestScore;
  final String lastAnalyzedAt;
  final int interviewCount;

  Resume({
    required this.id,
    required this.filename,
    required this.fileSize,
    required this.uploadedAt,
    required this.accessCount,
    required this.latestScore,
    required this.lastAnalyzedAt,
    required this.interviewCount,
  });

  factory Resume.fromJson(Map<String, dynamic> json) {
    return Resume(
      id: json['id'] ?? 0,
      filename: json['filename'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      uploadedAt: json['uploadedAt'] ?? '',
      accessCount: json['accessCount'] ?? 0,
      latestScore: json['latestScore'] ?? 0,
      lastAnalyzedAt: json['lastAnalyzedAt'] ?? '',
      interviewCount: json['interviewCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'filename': filename,
      'fileSize': fileSize,
      'uploadedAt': uploadedAt,
      'accessCount': accessCount,
      'latestScore': latestScore,
      'lastAnalyzedAt': lastAnalyzedAt,
      'interviewCount': interviewCount,
    };
  }
}

class ResumeListItem {
  final int id;
  final String filename;
  final int fileSize;
  final String uploadedAt;
  final int accessCount;
  final int latestScore;
  final String lastAnalyzedAt;
  final int interviewCount;
  final String analyzeStatus;

  ResumeListItem({
    required this.id,
    required this.filename,
    required this.fileSize,
    required this.uploadedAt,
    required this.accessCount,
    required this.latestScore,
    required this.lastAnalyzedAt,
    required this.interviewCount,
    required this.analyzeStatus,
  });

  factory ResumeListItem.fromJson(Map<String, dynamic> json) {
    return ResumeListItem(
      id: json['id'] ?? 0,
      filename: json['filename'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      uploadedAt: json['uploadedAt'] ?? '',
      accessCount: json['accessCount'] ?? 0,
      latestScore: json['latestScore'] ?? 0,
      lastAnalyzedAt: json['lastAnalyzedAt'] ?? '',
      interviewCount: json['interviewCount'] ?? 0,
      analyzeStatus: json['analyzeStatus'] ?? '',
    );
  }
}

class ResumeDetail {
  final int id;
  final String filename;
  final int fileSize;
  final String contentType;
  final String storageUrl;
  final String uploadedAt;
  final int accessCount;
  final String resumeText;
  final String analyzeStatus;
  final String analyzeError;
  final List<AnalysisHistory> analyses;
  final List<InterviewItem> interviews;

  ResumeDetail({
    required this.id,
    required this.filename,
    required this.fileSize,
    required this.contentType,
    required this.storageUrl,
    required this.uploadedAt,
    required this.accessCount,
    required this.resumeText,
    required this.analyzeStatus,
    required this.analyzeError,
    required this.analyses,
    required this.interviews,
  });

  factory ResumeDetail.fromJson(Map<String, dynamic> json) {
    return ResumeDetail(
      id: json['id'] ?? 0,
      filename: json['filename'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      contentType: json['contentType'] ?? '',
      storageUrl: json['storageUrl'] ?? '',
      uploadedAt: json['uploadedAt'] ?? '',
      accessCount: json['accessCount'] ?? 0,
      resumeText: json['resumeText'] ?? '',
      analyzeStatus: json['analyzeStatus'] ?? '',
      analyzeError: json['analyzeError'] ?? '',
      analyses: (json['analyses'] as List<dynamic>?)
              ?.map((e) => AnalysisHistory.fromJson(e))
              .toList() ??
          [],
      interviews: (json['interviews'] as List<dynamic>?)
              ?.map((e) => InterviewItem.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class AnalysisHistory {
  final int id;
  final int overallScore;
  final int contentScore;
  final int structureScore;
  final int skillMatchScore;
  final int expressionScore;
  final int projectScore;
  final String summary;
  final String analyzedAt;
  final List<String> strengths;
  final List<dynamic> suggestions;

  AnalysisHistory({
    required this.id,
    required this.overallScore,
    required this.contentScore,
    required this.structureScore,
    required this.skillMatchScore,
    required this.expressionScore,
    required this.projectScore,
    required this.summary,
    required this.analyzedAt,
    required this.strengths,
    required this.suggestions,
  });

  factory AnalysisHistory.fromJson(Map<String, dynamic> json) {
    return AnalysisHistory(
      id: json['id'] ?? 0,
      overallScore: json['overallScore'] ?? 0,
      contentScore: json['contentScore'] ?? 0,
      structureScore: json['structureScore'] ?? 0,
      skillMatchScore: json['skillMatchScore'] ?? 0,
      expressionScore: json['expressionScore'] ?? 0,
      projectScore: json['projectScore'] ?? 0,
      summary: json['summary'] ?? '',
      analyzedAt: json['analyzedAt'] ?? '',
      strengths: List<String>.from(json['strengths'] ?? []),
      suggestions: json['suggestions'] ?? [],
    );
  }
}

class InterviewItem {
  final int id;
  final String sessionId;
  final int totalQuestions;
  final String status;
  final String evaluateStatus;
  final int overallScore;
  final String createdAt;
  final String completedAt;
  final String? resumeFilename;

  InterviewItem({
    required this.id,
    required this.sessionId,
    required this.totalQuestions,
    required this.status,
    required this.evaluateStatus,
    required this.overallScore,
    required this.createdAt,
    required this.completedAt,
    this.resumeFilename,
  });

  factory InterviewItem.fromJson(Map<String, dynamic> json) {
    return InterviewItem(
      id: json['id'] ?? 0,
      sessionId: json['sessionId'] ?? '',
      totalQuestions: json['totalQuestions'] ?? 0,
      status: json['status'] ?? '',
      evaluateStatus: json['evaluateStatus'] ?? '',
      overallScore: json['overallScore'] ?? 0,
      createdAt: json['createdAt'] ?? '',
      completedAt: json['completedAt'] ?? '',
      resumeFilename: json['resumeFilename'],
    );
  }
}
