import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import 'data/log_origem_provider.dart';
import 'entity/evento_log.dart';
import 'entity/gerador_de_ids.dart';
import 'entity/log_repository.dart';
import 'entity/nivel_log.dart';
import 'entity/requisicao_log.dart';

@lazySingleton
class AppLogger {
  final LogRepository _repository;
  final LogOrigemProvider _origem;

  AppLogger(this._repository, this._origem);

  final String idSessao = GeradorDeIds.sessao();

  bool exibirNoDebug = kDebugMode;

  Future<void> iniciar() async {
    try {
      await _origem.iniciar();
    } catch (falha) {
      debugPrint('Falha ao iniciar o log: $falha');
    }
  }

  Future<void> sucesso(
    String categoria,
    String mensagem, {
    Map<String, Object?> atributos = const {},
    RequisicaoLog? requisicao,
  }) => _registrar(
    NivelLog.sucesso,
    categoria,
    mensagem,
    atributos: atributos,
    requisicao: requisicao,
  );

  Future<void> erro(
    String categoria,
    String mensagem, {
    Object? erro,
    bool tratado = true,
    Map<String, Object?> atributos = const {},
    RequisicaoLog? requisicao,
  }) => _registrar(
    NivelLog.erro,
    categoria,
    mensagem,
    atributos: atributos,
    requisicao: requisicao,
    erro: ErroLog(
      tipo: '${erro?.runtimeType ?? 'Desconhecido'}',
      tratado: tratado,
    ),
  );

  Future<void> _registrar(
    NivelLog nivel,
    String categoria,
    String mensagem, {
    required Map<String, Object?> atributos,
    RequisicaoLog? requisicao,
    ErroLog? erro,
  }) async {
    final evento = EventoLog(
      id: GeradorDeIds.evento(),
      dataHora: DateTime.now().toUtc(),
      nivel: nivel,
      categoria: categoria,
      mensagem: mensagem,
      requisicao: requisicao,
      atributos: atributos,
      erro: erro,
      idSessao: idSessao,
    );
    if (exibirNoDebug) _exibir(evento);
    try {
      await _repository.registrar(evento);
    } catch (falha) {
      debugPrint('Falha ao gravar log: $falha');
    }
  }

  void _exibir(EventoLog evento) {
    developer.log(
      jsonEncode({'id_sessao': idSessao, ...evento.toJson()}),
      name: 'app.log.${evento.nivel.name}',
      level: evento.nivel == NivelLog.erro ? 1000 : 800,
    );
  }
}
