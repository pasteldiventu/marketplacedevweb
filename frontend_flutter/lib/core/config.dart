import 'package:flutter/foundation.dart';

class AppConfig {
  static const String appName = 'Marketplace de Atas';

  /// URL da API. Prioridade:
  /// 1. `--dart-define=API_BASE_URL=...` (build Docker / CI)
  /// 2. Android emulador: 10.0.2.2
  /// 3. Web/Desktop local: localhost
  static String get baseUrl {
    const override = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (override.isNotEmpty) {
      return override;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://localhost:8000/api/v1';
  }

  static const double breakpoint = 600;
}
