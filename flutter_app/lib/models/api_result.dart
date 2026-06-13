class ApiResult<T> {
  final int code;
  final String message;
  final T data;

  ApiResult({
    required this.code,
    required this.message,
    required this.data,
  });

  factory ApiResult.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) {
    return ApiResult(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: fromJsonT(json['data']),
    );
  }

  factory ApiResult.voidResult(Map<String, dynamic> json) {
    return ApiResult(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: null as T,
    );
  }
}
