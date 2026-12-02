import 'package:flutter/foundation.dart';

import 'lembretes.dart';
import '../../../core/l10n/l10n.dart';

/// Mantém as notificações de acordo com as refeições, sem tela nenhuma: só
/// refaz a agenda quando a lista muda ou o usuário entra e sai da conta.
class AgendaDeLembretes {
  AgendaDeLembretes(
    this._notificador, {
    required this.logado,
    required this.refeicoes,
    required List<Listenable> mudancas,
  }) {
    Listenable.merge(mudancas).addListener(atualizar);
  }

  final Notificador _notificador;
  final bool Function() logado;
  final List<String> Function() refeicoes;

  String? _ultima;
  Future<void> _fila = Future.value();

  /// Em fila, para duas mudanças seguidas não se atropelarem.
  Future<void> atualizar() => _fila = _fila.then((_) async {
    final nomes = logado() ? refeicoes() : const <String>[];
    // o idioma entra na chave: ao trocar, os lembretes são reagendados
    final atual = nomes.isEmpty ? '' : [textos.localeName, ...nomes].join('\n');
    // ao abrir, nada a fazer até haver o que agendar (e sem pedir permissão)
    if (atual == _ultima || (atual.isEmpty && _ultima == null)) return;
    try {
      if (nomes.isEmpty) {
        await _notificador.cancelar();
      } else {
        await _notificador.agendar(lembretesDoDia(nomes));
      }
      _ultima = atual;
    } catch (erro) {
      // sem permissão ou sem suporte: o app segue normalmente
      debugPrint('Falha ao agendar lembretes: $erro');
    }
  });
}
