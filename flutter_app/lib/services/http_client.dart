import 'package:dio/dio.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:ai_interview_assistant/config/app_config.dart';
import 'package:ai_interview_assistant/models/api_result.dart';

class HttpClient {
  static final HttpClient _instance = HttpClient._internal();
  factory HttpClient() => _instance;

  late final Dio _dio;
  String _token = '';

  HttpClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(milliseconds: AppConfig.connectTimeout),
        receiveTimeout: const Duration(milliseconds: AppConfig.receiveTimeout),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          _handleError(error);
          return handler.next(error);
        },
      ),
    );
  }

  void setToken(String token) {
    _token = token;
  }

  void setBaseUrl(String url) {
    AppConfig.setBaseUrl(url);
    _dio.options.baseUrl = url;
  }

  void _handleError(DioException error) {
    final statusCode = error.response?.statusCode;
    if (statusCode == 404) return;

    String message = '网络异常';
    if (statusCode != null) {
      message = 'HTTP错误: $statusCode';
    } else if (error.type == DioExceptionType.connectionTimeout) {
      message = '连接超时';
    } else if (error.type == DioExceptionType.receiveTimeout) {
      message = '接收超时';
    } else if (error.type == DioExceptionType.connectionError) {
      message = '网络连接失败';
    }

    Fluttertoast.showToast(msg: message);
  }

  Future<ApiResult<T>> request<T>(
    String method,
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    int? timeout,
  }) async {
    try {
      final response = await _dio.request(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          method: method,
          receiveTimeout:
              timeout != null ? Duration(milliseconds: timeout) : null,
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('HTTP错误: ${response.statusCode}');
      }

      final result = response.data as Map<String, dynamic>;
      if (result['code'] != 200) {
        if (result['code'] == 429) {
          Fluttertoast.showToast(msg: '请求过于频繁，请稍后再试');
        }
        throw Exception(result['message'] ?? '请求失败');
      }

      return ApiResult<T>(
        code: result['code'] ?? 200,
        message: result['message'] ?? '',
        data: result['data'] as T,
      );
    } on DioException catch (e) {
      throw Exception(e.message ?? '请求失败');
    }
  }

  Future<void> requestStream(
    String path, {
    dynamic data,
    int? timeout,
  }) async {
    try {
      await _dio.request(
        path,
        data: data,
        options: Options(
          method: 'POST',
          headers: const {'Accept': 'text/event-stream'},
          receiveTimeout:
              timeout != null ? Duration(milliseconds: timeout) : null,
        ),
      );
    } on DioException catch (e) {
      throw Exception(e.message ?? '请求失败');
    }
  }

  Future<void> downloadFile(String path, String savePath) async {
    try {
      await _dio.download(
        path,
        savePath,
        options: Options(
          headers: const {'Accept': 'application/pdf'},
          receiveTimeout: const Duration(milliseconds: AppConfig.uploadTimeout),
        ),
      );
    } on DioException catch (e) {
      throw Exception(e.message ?? '下载失败');
    }
  }

  Future<ApiResult<T>> uploadFile<T>(
    String path,
    String filePath, {
    String fieldName = 'file',
    Map<String, String>? extraFields,
  }) async {
    try {
      final formData = FormData.fromMap({
        if (extraFields != null) ...extraFields,
        fieldName: await MultipartFile.fromFile(filePath),
      });

      final response = await _dio.post(
        path,
        data: formData,
        options: Options(
          receiveTimeout: const Duration(milliseconds: AppConfig.uploadTimeout),
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('HTTP错误: ${response.statusCode}');
      }

      final result = response.data as Map<String, dynamic>;
      if (result['code'] != 200) {
        throw Exception(result['message'] ?? '上传失败');
      }

      return ApiResult<T>(
        code: result['code'] ?? 200,
        message: result['message'] ?? '',
        data: result['data'] as T,
      );
    } on DioException catch (e) {
      Fluttertoast.showToast(msg: '上传失败: ${e.message}');
      throw Exception(e.message ?? '上传失败');
    }
  }
}

final httpClient = HttpClient();
