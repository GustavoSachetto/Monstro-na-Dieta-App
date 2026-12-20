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

class CanalNotificacao {
  const CanalNotificacao({required this.nome, required this.descricao});

  final String nome, descricao;
}

class FalaDoLembrete {
  const FalaDoLembrete(this.titulo, this.texto);

  final String titulo, texto;
}
