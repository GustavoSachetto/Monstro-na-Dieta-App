import 'package:injectable/injectable.dart';

import '../config/ia_config.dart';
import '../consts/api_endpoints.dart';

@lazySingleton
class AuthInterceptor {
  Map<String, String> headersFor(String url, {String? apiKey}) => {
    if (url == ApiEndpoints.gemini) 'x-goog-api-key': apiKey ?? IaConfig.chave,
  };
}
