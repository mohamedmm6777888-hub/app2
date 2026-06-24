class ApiConfig {
  static const String deepseekBaseUrl = 'https://api.deepseek.com';
  static const String chatEndpoint = '/v1/chat/completions';

  // 用户在设置页面填写自己的 API Key，保存在 SharedPreferences
  static String apiKey = '';

  static const String model = 'deepseek-chat';
  static const int maxTokens = 4096;
  static const double temperature = 0.7;
}