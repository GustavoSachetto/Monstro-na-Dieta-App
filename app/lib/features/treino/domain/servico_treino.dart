import '../../../core/domain/usuario_local.dart';
import '../../../core/utils/datas.dart';
import 'exercicio.dart';
import 'modelos_treino.dart';
import 'treino_repository.dart';

/// O que mudou na fila depois de marcar um exercício.
class MarcacaoExercicio {
  const MarcacaoExercicio({this.letra, this.completou = false});

  final String? letra;

  /// O treino da letra acabou de ser concluído.
  final bool completou;
}

/// Casos de uso do treino, usados pelas telas e pelo assistente.
class ServicoTreino {
  ServicoTreino(this.repo);

  final TreinoRepository repo;

  Future<Set<int>> feitosHoje() async => {
    for (final c in await repo.concluidos(chaveHoje())) c.exercicioId,
  };

  Future<MarcacaoExercicio> marcar(
    int exercicioId, {
    required bool concluido,
  }) async {
    final exercicios = await repo.exercicios();
    final ativo = await repo.plano(ativo: true);
    final alvo = exercicios.firstWhere((e) => e.id == exercicioId);
    final treino = ativo?.treinos
        .where((t) => t.id == alvo.treinoId)
        .firstOrNull;
    bool completo(Set<int> feitos) => exercicios
        .where((e) => e.treinoId == treino!.id)
        .every((e) => feitos.contains(e.id));

    final antes = treino != null && completo(await feitosHoje());
    await repo.marcar(chaveHoje(), exercicioId, concluido: concluido);
    if (treino == null) return const MarcacaoExercicio();
    final depois = completo(await feitosHoje());
    if (antes != depois) {
      // concluído vai para o fim da fila; desmarcado volta para a frente
      await repo.reordenarFila(
        rotacionarFila(
          [for (final t in ativo!.treinos) t.letra],
          treino.letra,
          completo: depois,
        ),
      );
    }
    return MarcacaoExercicio(letra: treino.letra, completou: !antes && depois);
  }

  /// Sem [letra], o exercício fica no próximo treino da fila.
  Future<void> adicionar(String nome, String repeticao, {String? letra}) async {
    final exercicios = await repo.exercicios();
    final treinos = (await repo.plano(ativo: true))?.treinos ?? const [];
    final treino = letra == null
        ? treinos.firstOrNull
        : treinos.where((t) => t.letra == letra).firstOrNull;
    await repo.salvarExercicio(
      Exercicio(
        usuarioId: usuarioLocal,
        treinoId: treino?.id,
        nome: nome,
        repeticao: repeticao,
        ordem: exercicios.fold(0, (m, e) => e.ordem >= m ? e.ordem + 1 : m),
      ),
    );
  }
}
