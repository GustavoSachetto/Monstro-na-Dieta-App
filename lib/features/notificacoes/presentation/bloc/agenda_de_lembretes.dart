import '../../../../core/log/log_result.dart';
import '../../../../core/log/app_logger.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/ui/l10n/l10n.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../idioma/presentation/bloc/idioma_bloc.dart';
import '../../../refeicoes/presentation/bloc/refeicoes_bloc.dart';
import '../../domain/entity/lembrete.dart';
import '../../domain/usecase/agendar_lembretes_usecase.dart';
import '../../domain/usecase/cancelar_lembretes_usecase.dart';
import '../../domain/usecase/montar_lembretes_usecase.dart';

@lazySingleton
class AgendaDeLembretes {
  final AuthBloc _auth;
  final RefeicoesBloc _refeicoes;
  final AppLogger _log;
  final MontarLembretesUseCase _montar;
  final AgendarLembretesUseCase _agendar;
  final CancelarLembretesUseCase _cancelar;
  final List<StreamSubscription<Object?>> _assinaturas = [];

  String? _ultima;
  Future<void> _fila = Future.value();

  AgendaDeLembretes(
    this._auth,
    this._refeicoes,
    this._log,
    IdiomaBloc idioma,
    this._montar,
    this._agendar,
    this._cancelar,
  ) {
    for (final fonte in [_auth.stream, _refeicoes.stream, idioma.stream]) {
      _assinaturas.add(fonte.listen((_) => atualizar()));
    }
  }

  Future<void> atualizar() => _fila = _fila.then((_) async {
    final nomes = _auth.logado
        ? [for (final r in _refeicoes.refeicoes) r.nome]
        : const <String>[];
    final atual = nomes.isEmpty ? '' : [textos.localeName, ...nomes].join('\n');
    if (atual == _ultima || (atual.isEmpty && _ultima == null)) return;
    try {
      final resultado = nomes.isEmpty
          ? await _cancelar().registrar(
              _log,
              'notificacoes',
              'cancelar_lembretes',
            )
          : await _agendar(_montar(nomes, _fala), _canal).registrar(
              _log,
              'notificacoes',
              'agendar_lembretes',
              atributos: {'quantidade': nomes.length},
            );
      if (resultado.isSuccess) _ultima = atual;
    } catch (erro) {
      debugPrint('Falha ao agendar lembretes: $erro');
      await _log.erro(
        'notificacoes',
        'falha_inesperada_ao_agendar',
        erro: erro,
      );
    }
  });

  CanalNotificacao get _canal => CanalNotificacao(
    nome: textos.canalLembretes,
    descricao: textos.canalLembretesDescricao,
  );

  FalaDoLembrete _fala(int posicao, int total, String nome) {
    if (posicao == 0) {
      return FalaDoLembrete(
        textos.lembretePrimeiraTitulo,
        textos.lembretePrimeiraTexto(nome),
      );
    }
    if (posicao == total - 1) {
      return FalaDoLembrete(
        textos.lembreteUltimaTitulo,
        textos.lembreteUltimaTexto(nome),
      );
    }
    final falas = [
      FalaDoLembrete(textos.lembreteBoraTitulo, textos.lembreteBoraTexto(nome)),
      FalaDoLembrete(
        textos.lembreteShapeTitulo,
        textos.lembreteShapeTexto(nome),
      ),
      FalaDoLembrete(
        textos.lembreteCobrarTitulo,
        textos.lembreteCobrarTexto(nome),
      ),
    ];
    return falas[(posicao - 1) % falas.length];
  }

  Future<void> fechar() async {
    for (final a in _assinaturas) {
      await a.cancel();
    }
  }
}
