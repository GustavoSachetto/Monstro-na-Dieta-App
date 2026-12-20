import 'package:injectable/injectable.dart';

import '../../domain/repository/diario_alteracoes.dart';
import '../datasource/local/diario_local_datasource.dart';

@LazySingleton(as: DiarioAlteracoes)
class DiarioAlteracoesImpl implements DiarioAlteracoes {
  final DiarioLocalDataSource _local;

  DiarioAlteracoesImpl(this._local);

  @override
  Future<List<String>> gravar(Future<void> Function() acao) =>
      _local.gravar(acao);

  @override
  Future<void> desfazer(List<String> registro) => _local.desfazer(registro);
}
