class InterviewSession {
  final String sessionId;
  final String resumeText;
  final int totalQuestions;
  final int currentQuestionIndex;
  final List<InterviewQuestion> questions;
  final String status;

  InterviewSession({
    required this.sessionId,
    required this.resumeText,
    required this.totalQuestions,
    required this.currentQuestionIndex,
    required this.questions,
    required this.status,
  });

  factory InterviewSession.fromJson(Map<String, dynamic> json) {
    return InterviewSession(
      sessionId: json['sessionId'] ?? '',
      resumeText: json['resumeText'] ?? '',
      totalQuestions: json['totalQuestions'] ?? 0,
      currentQuestionIndex: json['currentQuestionIndex'] ?? 0,
      questions: (json['questions'] as List<dynamic>?)
              ?.map((e) => InterviewQuestion.fromJson(e))
              .toList() ??
          [],
      status: json['status'] ?? '',
    );
  }
}

class InterviewQuestion {
  final int questionIndex;
  final String question;
  final String type;
  final String category;
  final String userAnswer;
  final int score;
  final String feedback;
  final bool isFollowUp;
  final int parentQuestionIndex;

  InterviewQuestion({
    required this.questionIndex,
    required this.question,
    required this.type,
    required this.category,
    required this.userAnswer,
    required this.score,
    required this.feedback,
    required this.isFollowUp,
    required this.parentQuestionIndex,
  });

  factory InterviewQuestion.fromJson(Map<String, dynamic> json) {
    return InterviewQuestion(
      questionIndex: json['questionIndex'] ?? 0,
      question: json['question'] ?? '',
      type: json['type'] ?? '',
      category: json['category'] ?? '',
      userAnswer: json['userAnswer'] ?? '',
      score: json['score'] ?? 0,
      feedback: json['feedback'] ?? '',
      isFollowUp: json['isFollowUp'] ?? false,
      parentQuestionIndex: json['parentQuestionIndex'] ?? 0,
    );
  }
}

class InterviewReport {
  final String sessionId;
  final int totalQuestions;
  final int overallScore;
  final List<CategoryScore> categoryScores;
  final List<QuestionEvaluation> questionDetails;
  final String overallFeedback;
  final List<String> strengths;
  final List<String> improvements;
  final List<ReferenceAnswer> referenceAnswers;

  InterviewReport({
    required this.sessionId,
    required this.totalQuestions,
    required this.overallScore,
    required this.categoryScores,
    required this.questionDetails,
    required this.overallFeedback,
    required this.strengths,
    required this.improvements,
    required this.referenceAnswers,
  });

  factory InterviewReport.fromJson(Map<String, dynamic> json) {
    return InterviewReport(
      sessionId: json['sessionId'] ?? '',
      totalQuestions: json['totalQuestions'] ?? 0,
      overallScore: json['overallScore'] ?? 0,
      categoryScores: (json['categoryScores'] as List<dynamic>?)
              ?.map((e) => CategoryScore.fromJson(e))
              .toList() ??
          [],
      questionDetails: (json['questionDetails'] as List<dynamic>?)
              ?.map((e) => QuestionEvaluation.fromJson(e))
              .toList() ??
          [],
      overallFeedback: json['overallFeedback'] ?? '',
      strengths: List<String>.from(json['strengths'] ?? []),
      improvements: List<String>.from(json['improvements'] ?? []),
      referenceAnswers: (json['referenceAnswers'] as List<dynamic>?)
              ?.map((e) => ReferenceAnswer.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class CategoryScore {
  final String category;
  final int score;
  final int questionCount;

  CategoryScore({
    required this.category,
    required this.score,
    required this.questionCount,
  });

  factory CategoryScore.fromJson(Map<String, dynamic> json) {
    return CategoryScore(
      category: json['category'] ?? '',
      score: json['score'] ?? 0,
      questionCount: json['questionCount'] ?? 0,
    );
  }
}

class QuestionEvaluation {
  final int questionIndex;
  final String question;
  final String category;
  final String userAnswer;
  final int score;
  final String feedback;

  QuestionEvaluation({
    required this.questionIndex,
    required this.question,
    required this.category,
    required this.userAnswer,
    required this.score,
    required this.feedback,
  });

  factory QuestionEvaluation.fromJson(Map<String, dynamic> json) {
    return QuestionEvaluation(
      questionIndex: json['questionIndex'] ?? 0,
      question: json['question'] ?? '',
      category: json['category'] ?? '',
      userAnswer: json['userAnswer'] ?? '',
      score: json['score'] ?? 0,
      feedback: json['feedback'] ?? '',
    );
  }
}

class ReferenceAnswer {
  final int questionIndex;
  final String question;
  final String referenceAnswer;
  final List<String> keyPoints;

  ReferenceAnswer({
    required this.questionIndex,
    required this.question,
    required this.referenceAnswer,
    required this.keyPoints,
  });

  factory ReferenceAnswer.fromJson(Map<String, dynamic> json) {
    return ReferenceAnswer(
      questionIndex: json['questionIndex'] ?? 0,
      question: json['question'] ?? '',
      referenceAnswer: json['referenceAnswer'] ?? '',
      keyPoints: List<String>.from(json['keyPoints'] ?? []),
    );
  }
}

class InterviewDetail {
  final int id;
  final String sessionId;
  final int totalQuestions;
  final String status;
  final String evaluateStatus;
  final String evaluateError;
  final int overallScore;
  final String overallFeedback;
  final String createdAt;
  final String completedAt;
  final List<dynamic> questions;
  final List<String> strengths;
  final List<String> improvements;
  final List<dynamic> referenceAnswers;
  final List<AnswerDetail> answers;

  InterviewDetail({
    required this.id,
    required this.sessionId,
    required this.totalQuestions,
    required this.status,
    required this.evaluateStatus,
    required this.evaluateError,
    required this.overallScore,
    required this.overallFeedback,
    required this.createdAt,
    required this.completedAt,
    required this.questions,
    required this.strengths,
    required this.improvements,
    required this.referenceAnswers,
    required this.answers,
  });

  factory InterviewDetail.fromJson(Map<String, dynamic> json) {
    return InterviewDetail(
      id: json['id'] ?? 0,
      sessionId: json['sessionId'] ?? '',
      totalQuestions: json['totalQuestions'] ?? 0,
      status: json['status'] ?? '',
      evaluateStatus: json['evaluateStatus'] ?? '',
      evaluateError: json['evaluateError'] ?? '',
      overallScore: json['overallScore'] ?? 0,
      overallFeedback: json['overallFeedback'] ?? '',
      createdAt: json['createdAt'] ?? '',
      completedAt: json['completedAt'] ?? '',
      questions: json['questions'] ?? [],
      strengths: List<String>.from(json['strengths'] ?? []),
      improvements: List<String>.from(json['improvements'] ?? []),
      referenceAnswers: json['referenceAnswers'] ?? [],
      answers: (json['answers'] as List<dynamic>?)
              ?.map((e) => AnswerDetail.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class AnswerDetail {
  final int questionIndex;
  final String question;
  final String category;
  final String userAnswer;
  final int score;
  final String feedback;
  final String referenceAnswer;
  final List<String> keyPoints;
  final String answeredAt;

  AnswerDetail({
    required this.questionIndex,
    required this.question,
    required this.category,
    required this.userAnswer,
    required this.score,
    required this.feedback,
    required this.referenceAnswer,
    required this.keyPoints,
    required this.answeredAt,
  });

  factory AnswerDetail.fromJson(Map<String, dynamic> json) {
    return AnswerDetail(
      questionIndex: json['questionIndex'] ?? 0,
      question: json['question'] ?? '',
      category: json['category'] ?? '',
      userAnswer: json['userAnswer'] ?? '',
      score: json['score'] ?? 0,
      feedback: json['feedback'] ?? '',
      referenceAnswer: json['referenceAnswer'] ?? '',
      keyPoints: List<String>.from(json['keyPoints'] ?? []),
      answeredAt: json['answeredAt'] ?? '',
    );
  }
}
