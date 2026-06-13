import 'package:ai_interview_assistant/models/resume.dart';
import 'package:ai_interview_assistant/models/api_result.dart';
import 'package:ai_interview_assistant/services/http_client.dart';

class ResumeService {
  static Future<ApiResult<dynamic>> upload(String filePath) async {
    return httpClient.uploadFile('/api/resumes/upload', filePath);
  }

  static Future<ApiResult<List<Resume>>> getList() async {
    final result = await httpClient.request<List<dynamic>>(
      'GET',
      '/api/resumes',
    );
    return ApiResult<List<Resume>>(
      code: result.code,
      message: result.message,
      data: result.data
          .map((e) => Resume.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static Future<ApiResult<ResumeDetail>> getDetail(int id) async {
    final result = await httpClient.request<Map<String, dynamic>>(
      'GET',
      '/api/resumes/$id/detail',
    );
    return ApiResult<ResumeDetail>(
      code: result.code,
      message: result.message,
      data: ResumeDetail.fromJson(result.data),
    );
  }

  static Future<ApiResult<void>> exportPdf(int id) async {
    final result = await httpClient.request<dynamic>('GET', '/api/resumes/$id/export');
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }

  static Future<ApiResult<void>> delete(int id) async {
    final result = await httpClient.request<dynamic>('DELETE', '/api/resumes/$id');
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }

  static Future<ApiResult<void>> reanalyze(int id) async {
    final result = await httpClient.request<dynamic>('POST', '/api/resumes/$id/reanalyze');
    return ApiResult<void>.voidResult({
      'code': result.code,
      'message': result.message,
    });
  }
}
