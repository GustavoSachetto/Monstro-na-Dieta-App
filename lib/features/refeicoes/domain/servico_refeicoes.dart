import '../../../core/domain/usuario_local.dart';
import '../../../core/utils/datas.dart';
import '../../alimentos/domain/alimento.dart';
import '../../alimentos/domain/alimento_repository.dart';
import '../../dieta/domain/dieta_repository.dart';
import '../../dieta/domain/meta_dieta.dart';
import 'macros.dart';
import 'montar_plano.dart';
import 'refeicao.dart';
import 'refeicao_repository.dart';
import 'registro_refeicao.dart';
import 'regras_refeicao.dart';
import '../../../core/l10n/l10n.dart';

/// Retrato de hoje, lido dos repositórios.
class PainelDoDia {
  const PainelDoDia({
    required this.refeicoes,
    required this.feitas,
    required this.alimentos,
    required this.meta,
    required this.kcalTreino,
    required this.extras,
    required this.plano,
  });

  final List<Refeicao> refeicoes;
  final Map<int, RegistroRefeicao> feitas;
  final List<Alimento> alimentos;
  final MetaDieta meta;
  final int kcalTreino;
  final Map<int, double> extras;
  final Map<int, List<RegistroItem>> plano;

  Macros get metaDoDia => metaComTreino(meta, kcalTreino);
  Macros get consumido => Macros.somar(feitas.values.map((r) => r.total));
}

/// Casos de uso das refeições, usados pelas telas e pelo assistente.
class ServicoRefeicoes {
  ServicoRefeicoes(this._repo, this._alimentos, this._dieta);

  final RefeicaoRepository _repo;
  final AlimentoRepository _alimentos;
  final DietaRepository _dieta;

  Future<Map<int, RegistroRefeicao>> _feitasHoje() async => {
    for (final r in await _repo.registrosDoDia(chaveHoje()))
      if (r.refeicaoId != null) r.refeicaoId!: r,
  };

  Future<PainelDoDia> painel() async {
    final refeicoes = await _repo.listar();
    final feitas = await _feitasHoje();
    final alimentos = await _alimentos.listar();
    final meta = await _dieta.metaAtual();
    final kcal = (await _repo.dia(chaveHoje()))?.kcalGastaTreino ?? 0;
    final extras = extrasDoDia(refeicoes, feitas, kcal);
    return PainelDoDia(
      refeicoes: refeicoes,
      feitas: feitas,
      alimentos: alimentos,
      meta: meta,
      kcalTreino: kcal,
      extras: extras,
      plano: montarPlano(
        refeicoes,
        alimentos.where((a) => a.ativo),
        meta,
        extras,
      ),
    );
  }

  Future<void> concluir(int refeicaoId) async {
    final p = await painel();
    final r = p.refeicoes.firstWhere((r) => r.id == refeicaoId);
    final itens = p.plano[refeicaoId]!;
    await _repo.registrar(
      chaveHoje(),
      RegistroRefeicao(
        refeicaoId: r.id,
        nomeRefeicao: r.nome,
        origem: Origem.planejada,
        kcalExtraTreino: p.extras[refeicaoId] ?? 0,
        total: Macros.somar(itens.map((i) => i.macros)),
        concluidaEm: DateTime.now(),
        itens: itens,
      ),
    );
  }

  Future<void> desfazer(int refeicaoId) async {
    final registro = (await _feitasHoje())[refeicaoId];
    if (registro != null) await _repo.removerRegistro(registro.id!);
  }

  /// Devolve a mensagem de erro, ou `null` se o nome pode ser usado.
  Future<String?> validarNome(String nome) async {
    if (nome.trim().isEmpty) return textos.deNomeARefeicao;
    final existe = (await _repo.listar()).any(
      (r) => r.nome.toLowerCase() == nome.trim().toLowerCase(),
    );
    return existe ? textos.refeicaoRepetida : null;
  }

  Future<String?> adicionar(String nome, int percentual) async {
    final falha = await validarNome(nome);
    if (falha != null) return falha;
    final refeicoes = await _repo.listar();
    final pct = refeicoes.isEmpty ? 100 : percentual.clamp(1, 90);
    await _repo.adicionar(
      Refeicao(
        usuarioId: usuarioLocal,
        nome: nome.trim(),
        percentualMeta: pct,
        ordem: refeicoes.fold(0, (m, r) => r.ordem >= m ? r.ordem + 1 : m),
      ),
      redistribuir(refeicoes, 100 - pct),
    );
    return null;
  }

  Future<void> excluir(int refeicaoId) async {
    final restantes = (await _repo.listar()).where((r) => r.id != refeicaoId);
    await _repo.excluir(refeicaoId, redistribuir(restantes.toList(), 100));
  }

  /// Sobe (-1) ou desce (+1) a refeição uma posição.
  Future<void> mover(int refeicaoId, int passo) async {
    final ids = [for (final r in await _repo.listar()) r.id!];
    final de = ids.indexOf(refeicaoId);
    final para = de + passo;
    if (de < 0 || para < 0 || para >= ids.length) return;
    ids
      ..removeAt(de)
      ..insert(para, refeicaoId);
    await _repo.reordenar(ids);
  }

  Future<void> adicionarAlimento(int refeicaoId, int alimentoId) =>
      _repo.adicionarAlimento(refeicaoId, alimentoId);

  Future<void> removerAlimento(int refeicaoId, int alimentoId) =>
      _repo.removerAlimento(refeicaoId, alimentoId);

  Future<void> definirQuantidade(
    int refeicaoId,
    int alimentoId,
    double? quantidade,
  ) => _repo.definirQuantidade(refeicaoId, alimentoId, quantidade);

  Future<void> salvarTreino(int kcal) =>
      _repo.salvarKcalTreino(chaveHoje(), kcal);
}
