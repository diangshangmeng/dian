import '../core/constants/app_constants.dart';

enum Environment {
  development,
  testing,
  production,
}

class EnvConfig {
  final String apiBaseUrl;
  final String imageBaseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final bool debugMode;
  final bool enableCache;
  final Duration defaultCacheDuration;

  EnvConfig({
    required this.apiBaseUrl,
    required this.imageBaseUrl,
    required this.connectTimeout,
    required this.receiveTimeout,
    required this.debugMode,
    this.enableCache = true,
    this.defaultCacheDuration = const Duration(seconds: AppConstants.cacheDefaultExpireSeconds),
  });
}

class Env {
  static Environment _currentEnv = Environment.development;

  static final Map<Environment, EnvConfig> _configs = {
    Environment.development: EnvConfig(
      apiBaseUrl: 'http://192.168.1.15:8080',
      imageBaseUrl: 'http://192.168.1.15:8080',
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      debugMode: true,
      enableCache: true,
      defaultCacheDuration: const Duration(seconds: AppConstants.cacheDefaultExpireSeconds),
    ),
    Environment.testing: EnvConfig(
      apiBaseUrl: 'https://api.dianshangmeng.tech',
      imageBaseUrl: 'https://api.dianshangmeng.tech',
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      debugMode: true,
      enableCache: true,
      defaultCacheDuration: const Duration(seconds: AppConstants.cacheDefaultExpireSeconds),
    ),
    Environment.production: EnvConfig(
      apiBaseUrl: 'https://api.dianshangmeng.tech',
      imageBaseUrl: 'https://api.dianshangmeng.tech',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      debugMode: false,
      enableCache: true,
      defaultCacheDuration: const Duration(seconds: AppConstants.cacheDefaultExpireSeconds),
    ),
  };

  static void setEnvironment(Environment env) {
    _currentEnv = env;
  }

  static void switchToDevelopment() => setEnvironment(Environment.development);
  static void switchToTesting() => setEnvironment(Environment.testing);
  static void switchToProduction() => setEnvironment(Environment.production);

  static EnvConfig get config => _configs[_currentEnv]!;
  static Environment get currentEnv => _currentEnv;
  static bool get isDevelopment => _currentEnv == Environment.development;
  static bool get isTesting => _currentEnv == Environment.testing;
  static bool get isProduction => _currentEnv == Environment.production;

  static String get apiBaseUrl => config.apiBaseUrl;
  static String get imageBaseUrl => config.imageBaseUrl;
  static Duration get connectTimeout => config.connectTimeout;
  static Duration get receiveTimeout => config.receiveTimeout;
  static bool get debugMode => config.debugMode;
  static bool get enableCache => config.enableCache;
  static Duration get defaultCacheDuration => config.defaultCacheDuration;
}
