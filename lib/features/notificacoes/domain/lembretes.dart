import '../../assistente/domain/prompts.dart';

/// Rotina considerada: acorda às 8h e dorme às 21h.
const horaDeAcordar = 8;
const horaDeDormir = 21;

class Lembrete {
  const Lembrete({
    required this.id,
    required this.hora,
    required this.minuto,
    required this.titulo,
    required this.texto,
  });

  final int id;
  final int hora, minuto;
  final String titulo, texto;
}

/// Um lembrete por refeição, na ordem em que aparecem no app. A primeira é ao
/// acordar, a última uma hora antes de dormir e as demais no meio, igualmente
/// espaçadas (com quatro: 8h, 12h, 16h e 20h).
List<Lembrete> lembretesDoDia(List<String> refeicoes) {
  const inicio = horaDeAcordar * 60;
  const fim = (horaDeDormir - 1) * 60;
  final passo = refeicoes.length < 2
      ? 0.0
      : (fim - inicio) / (refeicoes.length - 1);

  // a fala muda conforme o momento do dia
  (String, String) fala(int i) {
    final nome = refeicoes[i];
    if (i == 0) return Prompts.lembretePrimeira(nome);
    if (i == refeicoes.length - 1) return Prompts.lembreteUltima(nome);
    final falas = Prompts.lembretesDoMeio;
    final (titulo, texto) = falas[(i - 1) % falas.length];
    return (titulo, texto(nome));
  }

  Lembrete lembrete(int i) {
    final (titulo, texto) = fala(i);
    // de 5 em 5 minutos, para não cair em horários quebrados
    final minutos = ((inicio + passo * i) / 5).round() * 5;
    return Lembrete(
      id: i + 1,
      hora: minutos ~/ 60,
      minuto: minutos % 60,
      titulo: titulo,
      texto: texto,
    );
  }

  return [for (var i = 0; i < refeicoes.length; i++) lembrete(i)];
}

abstract interface class Notificador {
  /// Substitui os lembretes anteriores; eles se repetem todo dia.
  Future<void> agendar(List<Lembrete> lembretes);
  Future<void> cancelar();
}
