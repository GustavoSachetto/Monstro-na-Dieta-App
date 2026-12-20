import 'package:monstro_na_dieta/features/assistente/domain/usecase/prompts.dart';

import 'aparelho_falso.dart';

import 'package:monstro_na_dieta/core/client/rest_client.dart';
import 'package:monstro_na_dieta/features/assistente/data/datasource/remote/gemini_remote_datasource.dart';
import 'package:monstro_na_dieta/features/assistente/data/repository/modelo_gemini.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/modelo_ia.dart';

/// Modelo de mentira: devolve as respostas na ordem e guarda o que recebeu.
class ModeloFalso extends ModeloGemini {
  ModeloFalso()
    : super(RemotoSimulado((_, _) async => '{}'), loggerMudo(), chave: 'teste');

  final respostas = <RespostaModelo>[];
  final entradas = <List<Passo>>[];
  final instrucoes = <String>[];
  final resumidos = <List<Passo>>[];

  /// Ferramenta a chamar, seguida da fala final.
  void roteiro(List<(String, Map<String, Object?>)> chamadas, String fala) {
    respostas.addAll([
      RespostaModelo(
        passos: const [],
        chamadas: [
          for (final (i, (nome, args)) in chamadas.indexed)
            ChamadaFerramenta(id: 'c$i', nome: nome, argumentos: args),
        ],
      ),
      RespostaModelo(passos: const [], texto: fala),
    ]);
  }

  @override
  Future<RespostaModelo> gerar({
    required String instrucao,
    required List<Passo> entrada,
    required List<Map<String, Object?>> ferramentas,
  }) async {
    // o resumo não consome o roteiro nem conta como pergunta
    if ({Prompts.resumir('pt'), Prompts.resumir('en')}.contains(instrucao)) {
      resumidos.add([...entrada]);
      return RespostaModelo(passos: const [], texto: 'R${resumidos.length}');
    }
    entradas.add([...entrada]);
    instrucoes.add(instrucao);
    return respostas.isEmpty
        ? const RespostaModelo(passos: [], texto: 'Bora!')
        : respostas.removeAt(0);
  }
}

class RemotoSimulado implements GeminiRemoteDataSource {
  RemotoSimulado(this._resposta);

  final Future<String> Function(Map<String, Object?> corpo, String? chave)
  _resposta;
  final corpos = <Map<String, Object?>>[];
  final chaves = <String?>[];

  @override
  Future<RestResponse> gerar(
    Map<String, Object?> corpo, {
    String? chave,
    int tentativa = 1,
  }) {
    corpos.add(corpo);
    chaves.add(chave);
    return _resposta(corpo, chave).then((c) => RestResponse(200, c));
  }
}
