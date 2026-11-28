import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/domain/usuario_local.dart';
import '../domain/auth_repository.dart';
import '../domain/sessao.dart';

/// SIMULADO: aceita qualquer e-mail e senha e não fala com o Google.
/// Só guarda no aparelho que há alguém conectado. Troque por uma
/// implementação real antes de publicar.
class AuthRepositorySimulado implements AuthRepository {
  AuthRepositorySimulado(this._db);

  final Database _db;

  @override
  Future<Sessao?> sessaoAtual() async {
    final linhas = await _db.query('sessao', limit: 1);
    if (linhas.isEmpty) return null;
    final l = linhas.first;
    return Sessao(
      usuarioId: l['usuario_id'] as int,
      email: l['email'] as String,
      provedor: Provedor.values.byName(l['provedor'] as String),
      criadaEm: DateTime.parse(l['criada_em'] as String),
    );
  }

  Future<Sessao> _abrir(String email, Provedor provedor) async {
    await _db.transaction((txn) async {
      await txn.delete('sessao');
      await txn.insert('sessao', {
        'usuario_id': usuarioLocal,
        'email': email,
        'provedor': provedor.name,
        'criada_em': DateTime.now().toIso8601String(),
      });
    });
    return (await sessaoAtual())!;
  }

  @override
  Future<Sessao> entrarComSenha(String email, String senha) =>
      _abrir(email.trim(), Provedor.senha);

  @override
  Future<Sessao> entrarComGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return _abrir('voce@gmail.com', Provedor.google);
  }

  @override
  Future<void> atualizarEmail(String email) =>
      _db.update('sessao', {'email': email.trim()});

  @override
  Future<void> sair() => _db.delete('sessao');
}
