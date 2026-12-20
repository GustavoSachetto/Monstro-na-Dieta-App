import 'package:injectable/injectable.dart';

import '../entity/lembrete.dart';

const horaDeAcordar = 8;
const horaDeDormir = 21;

@injectable
class MontarLembretesUseCase {
  const MontarLembretesUseCase();

  List<Lembrete> call(
    List<String> refeicoes,
    FalaDoLembrete Function(int posicao, int total, String nome) falar,
  ) {
    const inicio = horaDeAcordar * 60;
    const fim = (horaDeDormir - 1) * 60;
    final passo = refeicoes.length < 2
        ? 0.0
        : (fim - inicio) / (refeicoes.length - 1);

    Lembrete lembrete(int i) {
      final fala = falar(i, refeicoes.length, refeicoes[i]);
      final minutos = ((inicio + passo * i) / 5).round() * 5;
      return Lembrete(
        id: i + 1,
        hora: minutos ~/ 60,
        minuto: minutos % 60,
        titulo: fala.titulo,
        texto: fala.texto,
      );
    }

    return [for (var i = 0; i < refeicoes.length; i++) lembrete(i)];
  }
}
