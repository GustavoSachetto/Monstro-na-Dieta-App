import 'package:flutter/foundation.dart';

import '../../../core/utils/datas.dart';
import '../domain/avaliacao.dart';
import '../domain/dieta_repository.dart';
import '../domain/meta_dieta.dart';
import '../domain/referencia_diaria.dart';
import '../domain/usuario.dart';

class DietaController extends ChangeNotifier {
  DietaController(this._repo);

  final DietaRepository _repo;
  late Usuario usuario;
  late Avaliacao avaliacao;
  late MetaDieta meta;

  /// Gravações em fila, para a digitação não gravar fora de ordem.
  Future<void> _fila = Future.value();

  Future<void> carregar() async {
    usuario = await _repo.obterUsuario();
    avaliacao = await _repo.ultimaAvaliacao();
    meta = await _repo.metaAtual();
    notifyListeners();
  }

  Future<void> _gravar(Future<void> Function() acao) {
    notifyListeners();
    return _fila = _fila.then((_) => acao());
  }

  void _recalcular() {
    meta = calcularReferencia(
      meta.copiar(vigenteDesde: chaveHoje()),
      sexo: usuario.sexo,
      pesoKg: avaliacao.pesoKg,
    );
  }

  Future<void> atualizarUsuario({String? nome, String? sexo, int? idade}) {
    final hoje = DateTime.now();
    usuario = usuario.copiar(
      nome: nome,
      sexo: sexo,
      dataNascimento: idade == null
          ? null
          : DateTime(hoje.year - idade, hoje.month, hoje.day),
    );
    if (sexo != null) _recalcular();
    final u = usuario, m = meta;
    return _gravar(() async {
      await _repo.salvarUsuario(u);
      if (sexo != null) await _repo.salvarMeta(m);
    });
  }

  Future<void> atualizarAvaliacao({
    String? data,
    double? alturaCm,
    double? pesoKg,
  }) {
    avaliacao = Avaliacao(
      usuarioId: usuario.id,
      data: data ?? avaliacao.data,
      alturaCm: alturaCm ?? avaliacao.alturaCm,
      pesoKg: pesoKg ?? avaliacao.pesoKg,
    );
    if (pesoKg != null) _recalcular();
    final a = avaliacao, m = meta;
    return _gravar(() async {
      await _repo.salvarAvaliacao(a);
      if (pesoKg != null) await _repo.salvarMeta(m);
    });
  }

  Future<void> atualizarMeta({
    Objetivo? objetivo,
    Biotipo? biotipo,
    double? pesoObjetivoKg,
    double? proteinaGKg,
    double? carboGKg,
    double? gorduraGKg,
  }) {
    final ajusteManual =
        proteinaGKg != null || carboGKg != null || gorduraGKg != null;
    meta = meta.copiar(
      // ajustar um número vira meta customizada
      objetivo: ajusteManual ? Objetivo.custom : objetivo,
      biotipo: biotipo,
      pesoObjetivoKg: pesoObjetivoKg,
      proteinaGKg: proteinaGKg,
      carboGKg: carboGKg,
      gorduraGKg: gorduraGKg,
    );
    _recalcular();
    final m = meta;
    return _gravar(() => _repo.salvarMeta(m));
  }
}
