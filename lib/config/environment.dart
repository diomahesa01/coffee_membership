enum Environment { development, staging, production }

class EnvironmentConfig {
  static const Environment current = Environment.development;

  static bool get isProduction => current == Environment.production;
  static bool get isStaging => current == Environment.staging;
  static bool get isDevelopment => current == Environment.development;
}
