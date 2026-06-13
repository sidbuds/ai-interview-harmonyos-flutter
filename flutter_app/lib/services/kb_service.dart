import 'package:ai_interview_assistant/models/knowledge_base.dart';
import 'package:ai_interview_assistant/models/api_result.dart';
import 'package:ai_interview_assistant/services/http_client.dart';

class KbService {
  static Future<ApiResult<dynamic>> upload(
    String filePath, {
    String? name,
    String? category,
  }) async {
    final extraFields = <String, String>{};
    if (name != null) extraFields['name'] = name;
    if (category != null) extraFields['category'] = category;
    return httpClient.uploadFile(
      '/api/knowledgebase/upload',
      filePath,
      extraFields: extraFields.isNotEmpty ? extraFields : null,
    );
  }

  static Future<ApiResult<List<KbDoc>>> list({
    String? sortBy,
    String? vectorStatus,
  }) async {
    final queryParams = <String, dynamic>{};
    if (sortBy != null) queryParams['sortBy'] = sortBy;
    if (vectorStatus != null) queryParams['vectorStatus'] = vectorStatus;

    final result = await httpClient.request<List<dynamic>>(
      'GET',
      '/api/knowledgebase/list',
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    return ApiResult<List<KbDoc>>(
      code: result.code,
      message: result.message,
      data: result.data
          .map((e) => KbDoc.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static Future<ApiResult<KnowledgeBaseItem>> getDetail(int id) async {
    final result = await httpClient.request<Map<String, dynamic>>(
      'GET',
      '/api/knowledgebase/$id',
    );
    return ApiResult<KnowledgeBaseItem>(
      code: result.code,
      message: result.message,
      data: KnowledgeBaseItem.fromJson(result.data),
    );
  }

  static Future<ApiResult<void>> delete(int id) async {
    final result = await httpClient.request<dynamic>('DELETE', '/api/knowledgebase/$id');
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }

  static Future<ApiResult<dynamic>> query(
    String question, {
    List<int>? knowledgeBaseIds,
  }) async {
    return httpClient.request<dynamic>(
      'POST',
      '/api/knowledgebase/query',
      data: {
        'question': question,
        if (knowledgeBaseIds != null) 'knowledgeBaseIds': knowledgeBaseIds,
      },
    );
  }

  static Future<ApiResult<void>> download(int id) async {
    final result = await httpClient.request<dynamic>('GET', '/api/knowledgebase/$id/download');
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }

  static Future<ApiResult<KnowledgeBaseStats>> stats() async {
    final result = await httpClient.request<Map<String, dynamic>>(
      'GET',
      '/api/knowledgebase/stats',
    );
    return ApiResult<KnowledgeBaseStats>(
      code: result.code,
      message: result.message,
      data: KnowledgeBaseStats.fromJson(result.data),
    );
  }

  static Future<ApiResult<List<KbDoc>>> search(String keyword) async {
    final result = await httpClient.request<List<dynamic>>(
      'GET',
      '/api/knowledgebase/search',
      queryParameters: {'keyword': keyword},
    );
    return ApiResult<List<KbDoc>>(
      code: result.code,
      message: result.message,
      data: result.data
          .map((e) => KbDoc.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static Future<ApiResult<List<String>>> getCategories() async {
    final result = await httpClient.request<List<dynamic>>(
      'GET',
      '/api/knowledgebase/categories',
    );
    return ApiResult<List<String>>(
      code: result.code,
      message: result.message,
      data: List<String>.from(result.data),
    );
  }

  static Future<ApiResult<List<KbDoc>>> getByCategory(String category) async {
    final result = await httpClient.request<List<dynamic>>(
      'GET',
      '/api/knowledgebase/category/$category',
    );
    return ApiResult<List<KbDoc>>(
      code: result.code,
      message: result.message,
      data: result.data
          .map((e) => KbDoc.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static Future<ApiResult<void>> updateCategory(int id, String category) async {
    final result = await httpClient.request<dynamic>(
      'PUT',
      '/api/knowledgebase/$id/category',
      data: {'category': category},
    );
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }

  static Future<ApiResult<void>> revectorize(int id) async {
    final result = await httpClient.request<dynamic>(
      'POST',
      '/api/knowledgebase/$id/revectorize',
    );
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }
}
