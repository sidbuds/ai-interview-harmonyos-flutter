class AppConfig {
  // 后端 API 基础地址。鸿蒙真机默认使用局域网后端地址，
  // Android 模拟器可改为 http://10.0.2.2:8080。
  static String baseUrl = 'http://10.123.5.53:8080';

  static const int connectTimeout = 10000;
  static const int receiveTimeout = 30000;
  static const int uploadTimeout = 60000;
  static const int longPollingTimeout = 180000;

  static const int ragPollingInterval = 2000;
  static const int ragMaxPollingAttempts = 45;
  static const int maxFileSize = 10 * 1024 * 1024;

  static const List<String> supportedFileTypes = ['pdf', 'docx', 'doc', 'txt'];
  static const List<int> questionCountOptions = [6, 8, 10, 12, 15];

  static const Map<String, String> categoryNames = {
    'PROJECT': '项目经历',
    'JAVA_BASIC': 'Java基础',
    'JAVA_COLLECTION': 'Java集合',
    'JAVA_CONCURRENT': 'Java并发',
    'MYSQL': 'MySQL',
    'REDIS': 'Redis',
    'SPRING': 'Spring',
    'SPRING_BOOT': 'Spring Boot',
  };

  static void setBaseUrl(String url) {
    baseUrl = url;
  }
}