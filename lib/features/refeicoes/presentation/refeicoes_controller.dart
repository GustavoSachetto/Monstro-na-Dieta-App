import 'package:flutter/foundation.dart';

import '../../../core/domain/foto.dart';
import '../../../core/utils/datas.dart';
import '../../alimentos/presentation/alimentos_controller.dart';
import '../../dieta/presentation/dieta_controller.dart';
import '../domain/dia.dart';
import '../domain/macros.dart';
import '../domain/montar_plano.dart';
import '../domain/prato_estimado.dart';
import '../domain/refeicao.dart';
import '../domain/refeicao_repository.dart';
import '../domain/registro_refeicao.dart';
import '../domain/servico_refeicoes.dart';

class RefeicoesController extends ChangeNotifier {
  RefeicoesController(this._repo, this._servico, this._alimentos, this._dieta) {
    // a meta ou os alimentos mudaram: as porções precisam ser refeitas
    _alimentos.addListener(_recalcular);
    _dieta.addListener(_recalcular);
  }

  final RefeicaoRepository _repo;
  final ServicoRefeicoes _servico;
  final AlimentosController _alimentos;
  final DietaController _dieta;

  List<Refeicao> refeicoes = const [];

  /// Registros de hoje, por id da refeição.
  Map<int, RegistroRefeicao> feitas = const {};
  List<ResumoDia> resumos = const [];
  int kcalTreinoHoje = 0;

  Map<int, double> extras = const {};
  Map<int, List<RegistroItem>> plano = const {};

  Future<void> carregar() async {
    final hoje = chaveHoje();
    refeicoes = await _repo.listar();
    feitas = {
      for (final r in await _repo.registrosDoDia(hoje))
        if (r.refeicaoId != null) r.refeicaoId!: r,
    };
    kcalTreinoHoje = (await _repo.dia(hoje))?.kcalGastaTreino ?? 0;
    resumos = await _repo.resumoDosDias();
    _recalcular();
  }

  Macros get metaDoDia => metaComTreino(_dieta.meta, kcalTreinoHoje);

  Macros get consumido => Macros.somar(feitas.values.map((r) => r.total));

  void _recalcular() {
    extras = extrasDoDia(refeicoes, feitas, kcalTreinoHoje);
    plano = montarPlano(refeicoes, _alimentos.ativos, _dieta.meta, extras);
    notifyListeners();
  }

  Future<void> concluir(Refeicao r) async {
    await _servico.concluir(r.id!);
    await carregar();
  }

  Future<void> desfazer(Refeicao r) async {
    await _servico.desfazer(r.id!);
    await carregar();
  }

  /// Comi fora: o prato estimado entra no lugar da refeição planejada.
  Future<void> substituir(
    Refeicao r,
    PratoEstimado prato,
    Uint8List foto,
  ) async {
    final itens = [
      for (final i in prato.itens.where((i) => i.quantidade > 0))
        RegistroItem(
          descricao: i.nome,
          quantidade: i.quantidade.toDouble(),
          unidade: 'g',
          macros: i.macros,
        ),
    ];
    await _repo.registrar(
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
    );
    await carregar();
  }

  /// Devolve a mensagem de erro, ou `null` se gravou.
  Future<String?> adicionar(String nome, int percentual) async {
    final falha = await _servico.adicionar(nome, percentual);
    if (falha == null) await carregar();
    return falha;
  }

  Future<void> excluir(Refeicao r) async {
    await _servico.excluir(r.id!);
    await carregar();
  }

  Future<void> mover(Refeicao r, int passo) async {
    await _servico.mover(r.id!, passo);
    await carregar();
  }

  Future<void> adicionarAlimento(Refeicao r, int alimentoId) async {
    await _servico.adicionarAlimento(r.id!, alimentoId);
    await carregar();
  }

  Future<void> removerAlimento(Refeicao r, int alimentoId) async {
    await _servico.removerAlimento(r.id!, alimentoId);
    await carregar();
  }

  Future<void> definirQuantidade(
    int refeicaoId,
    int alimentoId,
    double? quantidade,
  ) async {
    await _servico.definirQuantidade(refeicaoId, alimentoId, quantidade);
    await carregar();
  }

  Future<void> salvarTreino(int kcal) async {
    await _servico.salvarTreino(kcal);
    await carregar();
  }

  /// Gamificação: 10 XP por refeição concluída, 100 XP por nível.
  int get xpTotal => resumos.fold(0, (t, d) => t + d.concluidas * 10);
}
