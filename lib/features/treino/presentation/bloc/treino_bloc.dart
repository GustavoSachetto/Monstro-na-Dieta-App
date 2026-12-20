import '../../../../core/log/log_result.dart';
import '../../../../core/log/app_logger.dart';

import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/exercicio.dart';
import '../../domain/entity/grupo_muscular.dart';
import '../../domain/entity/maquina.dart';
import '../../domain/entity/plano_treino.dart';
import '../../domain/usecase/adicionar_exercicio_usecase.dart';
import '../../domain/usecase/adicionar_maquina_usecase.dart';
import '../../domain/usecase/excluir_exercicio_usecase.dart';
import '../../domain/usecase/excluir_maquina_usecase.dart';
import '../../domain/usecase/listar_dias_com_treino_usecase.dart';
import '../../domain/usecase/listar_exercicios_usecase.dart';
import '../../domain/usecase/listar_feitos_hoje_usecase.dart';
import '../../domain/usecase/listar_grupos_usecase.dart';
import '../../domain/usecase/listar_maquinas_usecase.dart';
import '../../domain/usecase/marcar_exercicio_usecase.dart';
import '../../domain/usecase/modelos_treino.dart';
import '../../domain/usecase/obter_plano_usecase.dart';
import '../../domain/usecase/salvar_modelo_usecase.dart';
import '../../domain/usecase/separar_treino_usecase.dart';

class TreinoState {
  final List<GrupoMuscular> grupos;
  final List<Maquina> maquinas;
  final PlanoTreino? ativo;
  final PlanoTreino? rascunho;
  final List<Exercicio> exercicios;
  final Set<int> feitosHoje;
  final Set<String> diasComTreino;
  final bool vendoMaquinas;
  final String? selecionadaBruta;

  const TreinoState({
    this.grupos = const [],
    this.maquinas = const [],
    this.ativo,
    this.rascunho,
    this.exercicios = const [],
    this.feitosHoje = const {},
    this.diasComTreino = const {},
    this.vendoMaquinas = false,
    this.selecionadaBruta,
  });

  TreinoState copiar({
    List<GrupoMuscular>? grupos,
    List<Maquina>? maquinas,
    PlanoTreino? Function()? ativo,
    PlanoTreino? Function()? rascunho,
    List<Exercicio>? exercicios,
    Set<int>? feitosHoje,
    Set<String>? diasComTreino,
    bool? vendoMaquinas,
    String? Function()? selecionada,
  }) => TreinoState(
    grupos: grupos ?? this.grupos,
    maquinas: maquinas ?? this.maquinas,
    ativo: ativo == null ? this.ativo : ativo(),
    rascunho: rascunho == null ? this.rascunho : rascunho(),
    exercicios: exercicios ?? this.exercicios,
    feitosHoje: feitosHoje ?? this.feitosHoje,
    diasComTreino: diasComTreino ?? this.diasComTreino,
    vendoMaquinas: vendoMaquinas ?? this.vendoMaquinas,
    selecionadaBruta: selecionada == null ? selecionadaBruta : selecionada(),
  );

  Map<String, List<String>> get modelo {
    final treinos = [...?rascunho?.treinos]
      ..sort((a, b) => a.letra.compareTo(b.letra));
    return {
      for (final t in treinos) t.letra: [for (final g in t.grupos) g.nome],
    };
  }

  List<String> get fila => [
    for (final t in ativo?.treinos ?? const <Treino>[])
      if (exercicios.any((e) => e.treinoId == t.id)) t.letra,
  ];

  String? get selecionada {
    final f = fila;
    if (f.isEmpty) return null;
    return f.contains(selecionadaBruta) ? selecionadaBruta : f.first;
  }

  Treino? get treinoAberto =>
      ativo?.treinos.where((t) => t.letra == selecionada).firstOrNull;

  List<Exercicio> get visiveis {
    final t = treinoAberto;
    return t == null
        ? exercicios
        : exercicios.where((e) => e.treinoId == t.id).toList();
  }
}

@lazySingleton
class TreinoBloc extends Cubit<TreinoState> {
  final AppLogger _log;
  final ListarGruposUseCase _grupos;
  final ListarMaquinasUseCase _maquinas;
  final ObterPlanoUseCase _plano;
  final ListarExerciciosUseCase _exercicios;
  final ListarFeitosHojeUseCase _feitosHoje;
  final ListarDiasComTreinoUseCase _diasComTreino;
  final MarcarExercicioUseCase _marcar;
  final AdicionarExercicioUseCase _adicionarExercicio;
  final ExcluirExercicioUseCase _excluirExercicio;
  final SalvarModeloUseCase _salvarModelo;
  final SepararTreinoUseCase _separar;
  final AdicionarMaquinaUseCase _adicionarMaquina;
  final ExcluirMaquinaUseCase _excluirMaquina;

  TreinoBloc(
    this._log,
    this._grupos,
    this._maquinas,
    this._plano,
    this._exercicios,
    this._feitosHoje,
    this._diasComTreino,
    this._marcar,
    this._adicionarExercicio,
    this._excluirExercicio,
    this._salvarModelo,
    this._separar,
    this._adicionarMaquina,
    this._excluirMaquina,
  ) : super(const TreinoState());

  List<GrupoMuscular> get grupos => state.grupos;

  List<Maquina> get maquinas => state.maquinas;

  PlanoTreino? get ativo => state.ativo;

  PlanoTreino? get rascunho => state.rascunho;

  List<Exercicio> get exercicios => state.exercicios;

  Set<int> get feitosHoje => state.feitosHoje;

  Set<String> get diasComTreino => state.diasComTreino;

  bool get vendoMaquinas => state.vendoMaquinas;

  Map<String, List<String>> get modelo => state.modelo;

  List<String> get fila => state.fila;

  String? get selecionada => state.selecionada;

  Treino? get treinoAberto => state.treinoAberto;

  List<Exercicio> get visiveis => state.visiveis;

  Future<void> carregar() async {
    final grupos = (await _grupos()).dataOrNull;
    final maquinas = (await _maquinas()).dataOrNull;
    final ativo = (await _plano(ativo: true)).dataOrNull;
    final rascunho = (await _plano(ativo: false)).dataOrNull;
    final exercicios = (await _exercicios()).dataOrNull;
    final feitos = (await _feitosHoje()).dataOrNull;
    final dias = (await _diasComTreino()).dataOrNull;
    emit(
      state.copiar(
        grupos: grupos,
        maquinas: maquinas,
        ativo: () => ativo,
        rascunho: () => rascunho,
        exercicios: exercicios,
        feitosHoje: feitos,
        diasComTreino: dias,
      ),
    );
  }

  void ver({required bool maquinas}) =>
      emit(state.copiar(vendoMaquinas: maquinas));

  void selecionar(String letra) => emit(state.copiar(selecionada: () => letra));

  Future<void> marcar(Exercicio e) async {
    final resultado = await _marcar(
      e.id!,
      concluido: !state.feitosHoje.contains(e.id),
    ).registrar(_log, 'treino', 'marcar_exercicio');
    final marcacao = resultado.dataOrNull;
    if (marcacao?.letra != null) {
      emit(state.copiar(selecionada: () => marcacao!.letra));
    }
    await carregar();
    if (marcacao == null || !marcacao.completou) return;
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (state.selecionadaBruta == marcacao.letra) {
      emit(state.copiar(selecionada: () => null));
    }
  }

  Future<void> adicionarExercicio(String nome, String repeticao) async {
    await _adicionarExercicio(
      nome,
      repeticao,
      letra: state.selecionada,
    ).registrar(_log, 'treino', 'adicionar_exercicio');
    await carregar();
  }

  Future<void> excluirExercicio(int id) async {
    await _excluirExercicio(id).registrar(_log, 'treino', 'excluir_exercicio');
    await carregar();
  }

  Future<void> escolherModelo(String nome) async {
    await _salvarModelo(modelosTreino[nome]!)
        .registrar(_log, 'treino', 'escolher_modelo');
    await carregar();
  }

  Future<void> moverGrupo(String grupo, String letra) async {
    final novo = {
      for (final e in state.modelo.entries)
        e.key: [...e.value.where((g) => g != grupo), if (e.key == letra) grupo],
    };
    await _salvarModelo(novo).registrar(_log, 'treino', 'mover_grupo');
    await carregar();
  }

  Future<void> separar() async {
    await _separar().registrar(_log, 'treino', 'separar_treino');
    emit(state.copiar(selecionada: () => null, vendoMaquinas: false));
    await carregar();
  }

  Future<Failure?> adicionarMaquina(
    String nome,
    String grupo,
    Uint8List? foto,
  ) async {
    final resultado = await _adicionarMaquina(
      nome,
      grupo,
      foto,
    ).registrar(_log, 'treino', 'adicionar_maquina');
    if (resultado case Error(:final failure)) return failure;
    await carregar();
    return null;
  }

  Future<void> excluirMaquina(int id) async {
    await _excluirMaquina(id).registrar(_log, 'treino', 'excluir_maquina');
    await carregar();
  }
}
