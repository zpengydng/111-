/// WorkBuddy BaaS 公开配置（与网页版 assets/js/cloud.js 保持一致）
class AppConfig {
  AppConfig._();

  static const String endpoint = 'https://paper-plaza-15389.app.workbuddy.host';
  static const String publishableKey =
      'wbpk_LVqn8N2iuByUQGWNh0P9Fl_CWxp49HAHS2JpWfj3lr82IvNVcdWYSpu';

  static const String authBase = '$endpoint/.cloud/auth';
  static const String dbBase = '$endpoint/.cloud/database/rest';
  static const String storageBase = '$endpoint/.cloud/storage';

  static const String accessKeyHeader = 'x-wb-webapp-access-key';
  static const String appVersionLabel = 'v104';
}
