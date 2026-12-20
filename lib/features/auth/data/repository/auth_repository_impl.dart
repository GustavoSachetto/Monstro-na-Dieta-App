import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/sessao.dart';
import '../../domain/repository/auth_repository.dart';
import '../datasource/local/sessao_local_datasource.dart';

/// SIMULADO: aceita qualquer e-mail e senha e não fala com o Google.
/// Só guarda no aparelho que há alguém conectado. Troque por uma
/// implementação real antes de publicar.
const _categoria = 'autenticacao';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final SessaoLocalDataSource _local;

  AuthRepositoryImpl(this._local);

  @override
  Future<Result<Sessao?>> sessaoAtual() => ErrorMapper.guard(
    _categoria,
    () async => (await _local.atual())?.toEntity(),
  );

  @override
  Future<Result<Sessao>> entrarComSenha(String email, String senha) =>
      ErrorMapper.guard(
        _categoria,
        () async =>
            (await _local.abrir(email.trim(), Provedor.senha.name)).toEntity(),
      );

  @override
  Future<Result<Sessao>> entrarComGoogle() =>
      ErrorMapper.guard(_categoria, () async {
        await Future<void>.delayed(const Duration(milliseconds: 800));
        return (await _local.abrir(
          'voce@gmail.com',
          Provedor.google.name,
        )).toEntity();
      });

  @override
  Future<Result<void>> sair() => ErrorMapper.guard(_categoria, _local.encerrar);
}
