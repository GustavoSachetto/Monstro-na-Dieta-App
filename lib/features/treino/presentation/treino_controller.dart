import 'package:flutter/foundation.dart';

import '../../../core/domain/foto.dart';
import '../../../core/domain/usuario_local.dart';
import '../../../core/utils/datas.dart';
import '../domain/exercicio.dart';
import '../domain/grupo_muscular.dart';
import '../domain/maquina.dart';
import '../domain/modelos_treino.dart';
import '../domain/plano_treino.dart';
import '../domain/servico_treino.dart';
import '../domain/treino_repository.dart';
import '../../../core/l10n/l10n.dart';

class TreinoController extends ChangeNotifier {
  TreinoController(this._servico);

  final ServicoTreino _servico;
  TreinoRepository get _repo => _servico.repo;

  List<GrupoMuscular> grupos = const [];
  List<Maquina> maquinas = const [];
  PlanoTreino? ativo;
  PlanoTreino? rascunho;
  List<Exercicio> exercicios = const [];
  Set<int> feitosHoje = const {};
  Set<String> diasComTreino = const {};

  bool vendoMaquinas = false;

  /// Letra aberta; nula = a primeira da fila.
  String? _selecionada;

  Future<void> carregar() async {
    grupos = await _repo.grupos();
    maquinas = await _repo.maquinas();
    ativo = await _repo.plano(ativo: true);
    rascunho = await _repo.plano(ativo: false);
    exercicios = await _repo.exercicios();
    feitosHoje = {
      for (final c in await _repo.concluidos(chaveHoje())) c.exercicioId,
    };
    diasComTreino = await _repo.diasComTreino();
    notifyListeners();
  }

  /// Modelo em configuração: letra -> grupos.
  Map<String, List<String>> get modelo {
    final treinos = [...?rascunho?.treinos]
      ..sort((a, b) => a.letra.compareTo(b.letra));
    return {
      for (final t in treinos) t.letra: [for (final g in t.grupos) g.nome],
    };
  }

  /// Letras com exercícios, na ordem da fila.
  List<String> get fila => [
    for (final t in ativo?.treinos ?? const <Treino>[])
      if (exercicios.any((e) => e.treinoId == t.id)) t.letra,
  ];

  String? get selecionada {
    final f = fila;
    if (f.isEmpty) return null;
    return f.contains(_selecionada) ? _selecionada : f.first;
  }

  Treino? get treinoAberto =>
      ativo?.treinos.where((t) => t.letra == selecionada).firstOrNull;

  List<Exercicio> get visiveis {
    final t = treinoAberto;
    return t == null
        ? exercicios
        : exercicios.where((e) => e.treinoId == t.id).toList();
  }

  void ver({required bool maquinas}) {
    vendoMaquinas = maquinas;
    notifyListeners();
  }

  void selecionar(String letra) {
    _selecionada = letra;
    notifyListeners();
  }

  Future<void> marcar(Exercicio e) async {
    final marcacao = await _servico.marcar(
      e.id!,
      concluido: !feitosHoje.contains(e.id),
    );
    _selecionada = marcacao.letra ?? _selecionada;
    await carregar();
    if (!marcacao.completou) return;
    // um instante para ver tudo marcado antes de passar ao próximo
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (_selecionada == marcacao.letra) {
      _selecionada = null;
      notifyListeners();
    }
  }

  Future<void> adicionarExercicio(String nome, String repeticao) async {
    await _servico.adicionar(nome, repeticao, letra: selecionada);
    await carregar();
  }

  Future<void> excluirExercicio(int id) async {
    await _repo.excluirExercicio(id);
    await carregar();
  }

  Future<void> escolherModelo(String nome) async {
    await _repo.salvarModelo(modelosTreino[nome]!);
    await carregar();
  }

  Future<void> moverGrupo(String grupo, String letra) async {
    final novo = {
      for (final e in modelo.entries)
        e.key: [...e.value.where((g) => g != grupo), if (e.key == letra) grupo],
    };
    await _repo.salvarModelo(novo);
    await carregar();
  }

  Future<void> separar() async {
    await _repo.separar();
    _selecionada = null;
    vendoMaquinas = false;
    await carregar();
  }

  Future<String?> adicionarMaquina(
    String nome,
    String grupo,
    Uint8List? foto,
  ) async {
    final limpo = nome.trim();
    if (limpo.isEmpty) return textos.deNomeAMaquina;
    if (maquinas.any((m) => m.nome.toLowerCase() == limpo.toLowerCase())) {
      return textos.maquinaRepetida;
    }
    await _repo.salvarMaquina(
      Maquina(
        usuarioId: usuarioLocal,
        grupo: grupos.firstWhere((g) => g.nome == grupo),
        nome: limpo,
        fotos: [
          if (foto != null) Foto(finalidade: FinalidadeFoto.capa, dados: foto),
        ],
      ),
    );
    await carregar();
    return null;
  }

  Future<void> excluirMaquina(int id) async {
    await _repo.excluirMaquina(id);
    await carregar();
  }
}
