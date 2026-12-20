import 'package:injectable/injectable.dart';

import '../../../../../core/client/rest_client.dart';
import '../../../../../core/consts/api_endpoints.dart';
import '../../../../../core/consts/ia_consts.dart';
import 'gemini_remote_datasource.dart';

@LazySingleton(as: GeminiRemoteDataSource, env: [Environment.prod])
class GeminiRemoteDataSourceImpl implements GeminiRemoteDataSource {
  final RestClient _client;

  GeminiRemoteDataSourceImpl(this._client);

  @override
  Future<RestResponse> gerar(
    Map<String, Object?> corpo, {
    String? chave,
    int tentativa = 1,
  }) async {
    final resposta = await _client.postJson(
      ApiEndpoints.gemini,
      body: corpo,
      timeout: IaConsts.tempoLimite,
      apiKey: chave,
      tentativa: tentativa,
    );
    return resposta;
  }
}
