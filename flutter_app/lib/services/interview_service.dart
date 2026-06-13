import 'package:ai_interview_assistant/models/api_result.dart';
import 'package:ai_interview_assistant/models/interview.dart';
import 'package:ai_interview_assistant/services/http_client.dart';

class InterviewService {
  static Future<ApiResult<InterviewSession>> create(
    int resumeId,
    int questionCount,
    String resumeText,
  ) async {
    final result = await httpClient.request<Map<String, dynamic>>(
      'POST',
      '/api/interview/sessions',
      data: {
        'resumeId': resumeId,
        'questionCount': questionCount,
        'resumeText': resumeText,
      },
    );
    return ApiResult<InterviewSession>(
      code: result.code,
      message: result.message,
      data: InterviewSession.fromJson(result.data),
    );
  }

  static Future<ApiResult<InterviewSession>> getSession(String sessionId) async {
    final result = await httpClient.request<Map<String, dynamic>>(
      'GET',
      '/api/interview/sessions/$sessionId',
    );
    return ApiResult<InterviewSession>(
      code: result.code,
      message: result.message,
      data: InterviewSession.fromJson(result.data),
    );
  }

  static Future<ApiResult<dynamic>> getCurrentQuestion(String sessionId) {
    return httpClient.request<dynamic>(
      'GET',
      '/api/interview/sessions/$sessionId/question',
    );
  }

  static Future<ApiResult<dynamic>> submitAnswer(
    String sessionId,
    int questionIndex,
    String answer,
  ) {
    return httpClient.request<dynamic>(
      'POST',
      '/api/interview/sessions/$sessionId/answers',
      data: {'questionIndex': questionIndex, 'answer': answer},
    );
  }

  static Future<ApiResult<void>> saveAnswer(
    String sessionId,
    int questionIndex,
    String answer,
  ) async {
    final result = await httpClient.request<dynamic>(
      'PUT',
      '/api/interview/sessions/$sessionId/answers',
      data: {'questionIndex': questionIndex, 'answer': answer},
    );
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }

  static Future<ApiResult<void>> complete(String sessionId) async {
    final result = await httpClient.request<dynamic>(
      'POST',
      '/api/interview/sessions/$sessionId/complete',
    );
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }

  static Future<ApiResult<InterviewReport>> getReport(String sessionId) async {
    final result = await httpClient.request<Map<String, dynamic>>(
      'GET',
      '/api/interview/sessions/$sessionId/report',
      timeout: 180000,
    );
    return ApiResult<InterviewReport>(
      code: result.code,
      message: result.message,
      data: InterviewReport.fromJson(result.data),
    );
  }

  static Future<ApiResult<InterviewDetail>> getDetail(String sessionId) async {
    final result = await httpClient.request<Map<String, dynamic>>(
      'GET',
      '/api/interview/sessions/$sessionId/details',
    );
    return ApiResult<InterviewDetail>(
      code: result.code,
      message: result.message,
      data: InterviewDetail.fromJson(result.data),
    );
  }

  static Future<ApiResult<void>> exportReport(String sessionId) async {
    final result = await httpClient.request<dynamic>(
      'GET',
      '/api/interview/sessions/$sessionId/export',
    );
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }

  static Future<void> downloadReport(String sessionId, String savePath) {
    return httpClient.downloadFile(
      '/api/interview/sessions/$sessionId/export',
      savePath,
    );
  }

  static Future<ApiResult<InterviewSession>> findUnfinished(int resumeId) async {
    try {
      final result = await httpClient.request<Map<String, dynamic>>(
        'GET',
        '/api/interview/sessions/unfinished/$resumeId',
      );
      return ApiResult<InterviewSession>(
        code: result.code,
        message: result.message,
        data: InterviewSession.fromJson(result.data),
      );
    } catch (e) {
      final errorMsg = e.toString();
      if (errorMsg.contains('未检测到') ||
          errorMsg.contains('未完成面试') ||
          errorMsg.contains('未找到') ||
          errorMsg.contains('404')) {
        return ApiResult<InterviewSession>(
          code: 200,
          message: 'OK',
          data: InterviewSession(
            sessionId: '',
            resumeText: '',
            totalQuestions: 0,
            currentQuestionIndex: 0,
            questions: [],
            status: '',
          ),
        );
      }
      rethrow;
    }
  }

  static Future<ApiResult<void>> delete(String sessionId) async {
    final result = await httpClient.request<dynamic>(
      'DELETE',
      '/api/interview/sessions/$sessionId',
    );
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }
}
