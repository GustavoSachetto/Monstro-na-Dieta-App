import '../../../../../core/client/rest_client.dart';

abstract class GeminiRemoteDataSource {
  Future<RestResponse> gerar(
    Map<String, Object?> corpo, {
    String? chave,
    int tentativa = 1,
  });
}
