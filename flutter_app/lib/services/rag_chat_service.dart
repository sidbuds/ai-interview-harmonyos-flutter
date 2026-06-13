import 'package:ai_interview_assistant/models/api_result.dart';
import 'package:ai_interview_assistant/models/rag_chat.dart';
import 'package:ai_interview_assistant/services/http_client.dart';

class RagChatService {
  static Future<ApiResult<RagSession>> create(
    List<int> knowledgeBaseIds, {
    String? title,
  }) async {
    final result = await httpClient.request<Map<String, dynamic>>(
      'POST',
      '/api/rag-chat/sessions',
      data: {'knowledgeBaseIds': knowledgeBaseIds, if (title != null) 'title': title},
    );
    return ApiResult<RagSession>(
      code: result.code,
      message: result.message,
      data: RagSession.fromJson(result.data),
    );
  }

  static Future<ApiResult<List<RagSession>>> list() async {
    final result = await httpClient.request<List<dynamic>>(
      'GET',
      '/api/rag-chat/sessions',
    );
    return ApiResult<List<RagSession>>(
      code: result.code,
      message: result.message,
      data: result.data
          .map((e) => RagSession.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static Future<ApiResult<RagSessionDetail>> getDetail(int sessionId) async {
    final result = await httpClient.request<Map<String, dynamic>>(
      'GET',
      '/api/rag-chat/sessions/$sessionId',
    );
    return ApiResult<RagSessionDetail>(
      code: result.code,
      message: result.message,
      data: RagSessionDetail.fromJson(result.data),
    );
  }

  static Future<ApiResult<void>> updateTitle(int sessionId, String title) async {
    final result = await httpClient.request<dynamic>(
      'PUT',
      '/api/rag-chat/sessions/$sessionId/title',
      data: {'title': title},
    );
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }

  static Future<ApiResult<void>> togglePin(int sessionId) async {
    final result = await httpClient.request<dynamic>(
      'PUT',
      '/api/rag-chat/sessions/$sessionId/pin',
    );
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }

  static Future<ApiResult<void>> updateKnowledgeBases(
    int sessionId,
    List<int> knowledgeBaseIds,
  ) async {
    final result = await httpClient.request<dynamic>(
      'PUT',
      '/api/rag-chat/sessions/$sessionId/knowledge-bases',
      data: {'knowledgeBaseIds': knowledgeBaseIds},
    );
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }

  static Future<ApiResult<void>> delete(int sessionId) async {
    final result = await httpClient.request<dynamic>(
      'DELETE',
      '/api/rag-chat/sessions/$sessionId',
    );
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }

  static Future<void> sendMessage(int sessionId, String question) {
    return httpClient.requestStream(
      '/api/rag-chat/sessions/$sessionId/messages/stream',
      data: {'question': question},
      timeout: 180000,
    );
  }
}
