import '../../../../core/log/log_result.dart';
import '../../../../core/log/app_logger.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/utils/datas.dart';
import '../../domain/entity/avaliacao.dart';
import '../../domain/entity/meta_dieta.dart';
import '../../domain/entity/usuario.dart';
import '../../domain/usecase/calcular_referencia.dart';
import '../../domain/usecase/meta_atual_usecase.dart';
import '../../domain/usecase/obter_usuario_usecase.dart';
import '../../domain/usecase/salvar_avaliacao_usecase.dart';
import '../../domain/usecase/salvar_meta_usecase.dart';
import '../../domain/usecase/salvar_usuario_usecase.dart';
import '../../domain/usecase/ultima_avaliacao_usecase.dart';
import '../../../../core/utils/result.dart';

class DietaState {
  final Usuario? usuario;
  final Avaliacao? avaliacao;
  final MetaDieta? meta;

  const DietaState({this.usuario, this.avaliacao, this.meta});
}

@lazySingleton
class DietaBloc extends Cubit<DietaState> {
  final AppLogger _log;
  final ObterUsuarioUseCase _obterUsuario;
  final SalvarUsuarioUseCase _salvarUsuario;
  final UltimaAvaliacaoUseCase _ultimaAvaliacao;
  final SalvarAvaliacaoUseCase _salvarAvaliacao;
  final MetaAtualUseCase _metaAtual;
  final SalvarMetaUseCase _salvarMeta;

  DietaBloc(
    this._log,
    this._obterUsuario,
    this._salvarUsuario,
    this._ultimaAvaliacao,
    this._salvarAvaliacao,
    this._metaAtual,
    this._salvarMeta,
  ) : super(const DietaState());

  Future<void> _fila = Future.value();

  Usuario get usuario => state.usuario!;

  Avaliacao get avaliacao => state.avaliacao!;

  MetaDieta get meta => state.meta!;

  Future<void> carregar() async {
    final usuario = (await _obterUsuario()).dataOrNull;
    final avaliacao = (await _ultimaAvaliacao()).dataOrNull;
    final meta = (await _metaAtual()).dataOrNull;
    emit(DietaState(usuario: usuario, avaliacao: avaliacao, meta: meta));
  }

  Future<void> _gravar(Future<void> Function() acao) =>
      _fila = _fila.then((_) => acao());

  MetaDieta _recalcular(MetaDieta meta, String sexo, double pesoKg) =>
      calcularReferencia(
        meta.copiar(vigenteDesde: chaveHoje()),
        sexo: sexo,
        pesoKg: pesoKg,
      );

  Future<void> atualizarUsuario({String? nome, String? sexo, int? idade}) {
    final hoje = DateTime.now();
    final usuario = this.usuario.copiar(
      nome: nome,
      sexo: sexo,
      dataNascimento: idade == null
          ? null
          : DateTime(hoje.year - idade, hoje.month, hoje.day),
    );
    final meta = sexo == null
        ? this.meta
        : _recalcular(this.meta, usuario.sexo, avaliacao.pesoKg);
    emit(DietaState(usuario: usuario, avaliacao: avaliacao, meta: meta));
    return _gravar(() async {
      await _salvarUsuario(usuario).registrar(_log, 'dieta', 'salvar_usuario');
      if (sexo != null) {
        await _salvarMeta(meta).registrar(_log, 'dieta', 'salvar_meta');
      }
    });
  }

  Future<void> atualizarAvaliacao({
    String? data,
    double? alturaCm,
    double? pesoKg,
  }) {
    final avaliacao = Avaliacao(
      usuarioId: usuario.id,
      data: data ?? this.avaliacao.data,
      alturaCm: alturaCm ?? this.avaliacao.alturaCm,
      pesoKg: pesoKg ?? this.avaliacao.pesoKg,
    );
    final meta = pesoKg == null
        ? this.meta
        : _recalcular(this.meta, usuario.sexo, avaliacao.pesoKg);
    emit(DietaState(usuario: usuario, avaliacao: avaliacao, meta: meta));
    return _gravar(() async {
      await _salvarAvaliacao(avaliacao)
          .registrar(_log, 'dieta', 'salvar_avaliacao');
      if (pesoKg != null) {
        await _salvarMeta(meta).registrar(_log, 'dieta', 'salvar_meta');
      }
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
    final alterada = meta.copiar(
      objetivo: ajusteManual ? Objetivo.custom : objetivo,
      biotipo: biotipo,
      pesoObjetivoKg: pesoObjetivoKg,
      proteinaGKg: proteinaGKg,
      carboGKg: carboGKg,
      gorduraGKg: gorduraGKg,
    );
    final nova = _recalcular(alterada, usuario.sexo, avaliacao.pesoKg);
    emit(DietaState(usuario: usuario, avaliacao: avaliacao, meta: nova));
    return _gravar(() => _salvarMeta(nova));
  }
}
