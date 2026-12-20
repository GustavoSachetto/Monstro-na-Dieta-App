class RequisicaoLog {
  final String metodo;
  final String endpoint;
  final DateTime iniciadaEm;
  final DateTime concluidaEm;
  final int tentativa;

  const RequisicaoLog({
    required this.metodo,
    required this.endpoint,
    required this.iniciadaEm,
    required this.concluidaEm,
    this.tentativa = 1,
  });

  int get duracaoMs => concluidaEm.difference(iniciadaEm).inMilliseconds;

  Map<String, Object?> toJson() => {
    'metodo': metodo,
    'endpoint': endpoint,
    'iniciada_em': iniciadaEm.toUtc().toIso8601String(),
    'concluida_em': concluidaEm.toUtc().toIso8601String(),
    'duracao_ms': duracaoMs,
    'tentativa': tentativa,
  };

  static RequisicaoLog fromJson(Map<String, Object?> j) => RequisicaoLog(
    metodo: j['metodo'] as String,
    endpoint: j['endpoint'] as String,
    iniciadaEm: DateTime.parse(j['iniciada_em'] as String),
    concluidaEm: DateTime.parse(j['concluida_em'] as String),
    tentativa: j['tentativa'] as int? ?? 1,
  );
}
