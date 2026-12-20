import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/client/rest_client.dart';
import '../../../../../core/consts/api_endpoints.dart';
import 'conexao_remote_datasource.dart';

@LazySingleton(as: ConexaoRemoteDataSource, env: [Environment.prod])
class ConexaoRemoteDataSourceImpl implements ConexaoRemoteDataSource {
  final RestClient _client;

  ConexaoRemoteDataSourceImpl(this._client);

  @override
  Future<bool> responde() async {
    if (kIsWeb) return true;
    try {
      await _client.get(
        ApiEndpoints.testeDeRede,
        timeout: const Duration(seconds: 6),
        registrarLog: false,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
