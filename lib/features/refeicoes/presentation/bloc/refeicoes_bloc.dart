import '../../../../core/log/log_result.dart';
import '../../../../core/log/app_logger.dart';

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/datas.dart';
import '../../../../core/utils/result.dart';
import '../../../alimentos/presentation/bloc/alimentos_bloc.dart';
import '../../../dia/domain/entity/dia.dart';
import '../../../dieta/presentation/bloc/dieta_bloc.dart';
import '../../../foto/domain/entity/foto.dart';
import '../../domain/entity/macros.dart';
import '../../domain/entity/refeicao.dart';
import '../../domain/entity/registro_refeicao.dart';
import '../../domain/usecase/adicionar_alimento_na_refeicao_usecase.dart';
import '../../domain/usecase/adicionar_refeicao_usecase.dart';
import '../../domain/usecase/concluir_refeicao_usecase.dart';
import '../../domain/usecase/definir_quantidade_na_refeicao_usecase.dart';
import '../../domain/usecase/desfazer_refeicao_usecase.dart';
import '../../domain/usecase/excluir_refeicao_usecase.dart';
import '../../domain/usecase/listar_refeicoes_usecase.dart';
import '../../domain/usecase/listar_registros_do_dia_usecase.dart';
import '../../domain/usecase/montar_plano.dart';
import '../../domain/usecase/mover_refeicao_usecase.dart';
import '../../domain/usecase/obter_dia_usecase.dart';
import '../../domain/usecase/registrar_refeicao_usecase.dart';
import '../../domain/usecase/remover_alimento_da_refeicao_usecase.dart';
import '../../domain/usecase/resumir_dias_usecase.dart';
import '../../domain/usecase/salvar_treino_do_dia_usecase.dart';
import 'prato_estimado.dart';

class RefeicoesState {
  final List<Refeicao> refeicoes;
  final Map<int, RegistroRefeicao> feitas;
  final List<ResumoDia> resumos;
  final int kcalTreinoHoje;
  final Map<int, double> extras;
  final Map<int, List<RegistroItem>> plano;
  final Failure? falha;

  const RefeicoesState({
    this.refeicoes = const [],
    this.feitas = const {},
    this.resumos = const [],
    this.kcalTreinoHoje = 0,
    this.extras = const {},
    this.plano = const {},
    this.falha,
  });

  RefeicoesState copiar({
    List<Refeicao>? refeicoes,
    Map<int, RegistroRefeicao>? feitas,
    List<ResumoDia>? resumos,
    int? kcalTreinoHoje,
    Map<int, double>? extras,
    Map<int, List<RegistroItem>>? plano,
    Failure? falha,
  }) => RefeicoesState(
    refeicoes: refeicoes ?? this.refeicoes,
    feitas: feitas ?? this.feitas,
    resumos: resumos ?? this.resumos,
    kcalTreinoHoje: kcalTreinoHoje ?? this.kcalTreinoHoje,
    extras: extras ?? this.extras,
    plano: plano ?? this.plano,
    falha: falha,
  );
}

@lazySingleton
class RefeicoesBloc extends Cubit<RefeicoesState> {
  final AppLogger _log;
  final ListarRefeicoesUseCase _listar;
  final ListarRegistrosDoDiaUseCase _registros;
  final ObterDiaUseCase _obterDia;
  final ResumirDiasUseCase _resumir;
  final ConcluirRefeicaoUseCase _concluir;
  final DesfazerRefeicaoUseCase _desfazer;
  final RegistrarRefeicaoUseCase _registrar;
  final AdicionarRefeicaoUseCase _adicionar;
  final ExcluirRefeicaoUseCase _excluir;
  final MoverRefeicaoUseCase _mover;
  final AdicionarAlimentoNaRefeicaoUseCase _adicionarAlimento;
  final RemoverAlimentoDaRefeicaoUseCase _removerAlimento;
  final DefinirQuantidadeNaRefeicaoUseCase _definirQuantidade;
  final SalvarTreinoDoDiaUseCase _salvarTreino;
  final AlimentosBloc _alimentos;
  final DietaBloc _dieta;
  late final StreamSubscription<AlimentosState> _ouveAlimentos;
  late final StreamSubscription<DietaState> _ouveDieta;

  RefeicoesBloc(
    this._log,
    this._listar,
    this._registros,
    this._obterDia,
    this._resumir,
    this._concluir,
    this._desfazer,
    this._registrar,
    this._adicionar,
    this._excluir,
    this._mover,
    this._adicionarAlimento,
    this._removerAlimento,
    this._definirQuantidade,
    this._salvarTreino,
    this._alimentos,
    this._dieta,
  ) : super(const RefeicoesState()) {
    _ouveAlimentos = _alimentos.stream.listen((_) => _recalcular());
    _ouveDieta = _dieta.stream.listen((_) => _recalcular());
  }

  List<Refeicao> get refeicoes => state.refeicoes;

  Map<int, RegistroRefeicao> get feitas => state.feitas;

  List<ResumoDia> get resumos => state.resumos;

  int get kcalTreinoHoje => state.kcalTreinoHoje;

  Map<int, double> get extras => state.extras;

  Map<int, List<RegistroItem>> get plano => state.plano;

  Macros get metaDoDia => metaComTreino(_dieta.meta, state.kcalTreinoHoje);

  Macros get consumido => Macros.somar(state.feitas.values.map((r) => r.total));

  int get xpTotal => state.resumos.fold(0, (t, d) => t + d.concluidas * 10);

  Future<void> carregar() async {
    final hoje = chaveHoje();
    final lista = (await _listar()).dataOrNull ?? state.refeicoes;
    final feitas = <int, RegistroRefeicao>{
      for (final r
          in (await _registros(hoje)).dataOrNull ?? const <RegistroRefeicao>[])
        if (r.refeicaoId != null) r.refeicaoId!: r,
    };
    final kcal = (await _obterDia(hoje)).dataOrNull?.kcalGastaTreino ?? 0;
    final resumos = (await _resumir()).dataOrNull ?? state.resumos;
    emit(
      state.copiar(
        refeicoes: lista,
        feitas: feitas,
        kcalTreinoHoje: kcal,
        resumos: resumos,
      ),
    );
    _recalcular();
  }

  void _recalcular() {
    if (_dieta.state.meta == null) return;
    final extras = extrasDoDia(
      state.refeicoes,
      state.feitas,
      state.kcalTreinoHoje,
    );
    final plano = montarPlano(
      state.refeicoes,
      _alimentos.ativos,
      _dieta.meta,
      extras,
    );
    emit(state.copiar(extras: extras, plano: plano));
  }

  Future<void> _aplicar(
    String nome,
    Future<Result<void>> Function() acao,
  ) async {
    final resultado = await acao().registrar(_log, 'refeicoes', nome);
    await carregar();
    if (resultado case Error(:final failure)) {
      emit(state.copiar(falha: failure));
    }
  }

  Future<void> concluir(Refeicao r) =>
      _aplicar('concluir_refeicao', () => _concluir(r.id!));

  Future<void> desfazer(Refeicao r) =>
      _aplicar('desfazer_refeicao', () => _desfazer(r.id!));

  Future<void> substituir(Refeicao r, PratoEstimado prato, Uint8List foto) {
    final itens = [
      for (final i in prato.itens.where((i) => i.quantidade > 0))
        RegistroItem(
          descricao: i.nome,
          quantidade: i.quantidade.toDouble(),
          unidade: 'g',
          macros: i.macros,
        ),
    ];
    return _aplicar(
      'substituir_refeicao',
      () => _registrar(
        chaveHoje(),
        RegistroRefeicao(
          refeicaoId: r.id,
          nomeRefeicao: r.nome,
          origem: Origem.fora,
          pesoTotalPratoG: prato.pesoInformado > 0 ? prato.pesoInformado : null,
          total: prato.total,
          concluidaEm: DateTime.now(),
          itens: itens,
          foto: Foto(finalidade: FinalidadeFoto.prato, dados: foto),
        ),
      ),
    );
  }

  Future<Failure?> adicionar(String nome, int percentual) async {
    final resultado = await _adicionar(
      nome,
      percentual,
    ).registrar(_log, 'refeicoes', 'adicionar_refeicao');
    if (resultado case Error(:final failure)) return failure;
    await carregar();
    return null;
  }

  Future<void> excluir(Refeicao r) =>
      _aplicar('excluir_refeicao', () => _excluir(r.id!));

  Future<void> mover(Refeicao r, int passo) =>
      _aplicar('mover_refeicao', () => _mover(r.id!, passo));

  Future<void> adicionarAlimento(Refeicao r, int alimentoId) => _aplicar(
    'adicionar_alimento_refeicao',
    () => _adicionarAlimento(r.id!, alimentoId),
  );

  Future<void> removerAlimento(Refeicao r, int alimentoId) => _aplicar(
    'remover_alimento_refeicao',
    () => _removerAlimento(r.id!, alimentoId),
  );

  Future<void> definirQuantidade(
    int refeicaoId,
    int alimentoId,
    double? quantidade,
  ) => _aplicar(
    'definir_quantidade',
    () => _definirQuantidade(refeicaoId, alimentoId, quantidade),
  );

  Future<void> salvarTreino(int kcal) =>
      _aplicar('salvar_treino_do_dia', () => _salvarTreino(kcal));

  @override
  Future<void> close() {
    _ouveAlimentos.cancel();
    _ouveDieta.cancel();
    return super.close();
  }
}
