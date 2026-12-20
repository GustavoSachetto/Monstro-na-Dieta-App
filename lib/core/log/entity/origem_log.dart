class DispositivoLog {
  final String sistemaOperacional;
  final String modelo;

  const DispositivoLog({
    required this.sistemaOperacional,
    required this.modelo,
  });

  Map<String, Object?> toJson() => {
    'sistema_operacional': sistemaOperacional,
    'modelo': modelo,
  };
}

class RedeLog {
  final String tipo;
  final bool vpnAtiva;

  const RedeLog({required this.tipo, required this.vpnAtiva});

  Map<String, Object?> toJson() => {'tipo': tipo, 'vpn_ativa': vpnAtiva};
}

class OrigemLog {
  final String tipo;
  final String plataforma;
  final String versao;
  final String compilacao;
  final String ambiente;
  final DispositivoLog dispositivo;
  final RedeLog rede;

  const OrigemLog({
    required this.tipo,
    required this.plataforma,
    required this.versao,
    required this.compilacao,
    required this.ambiente,
    required this.dispositivo,
    required this.rede,
  });

  Map<String, Object?> toJson() => {
    'tipo': tipo,
    'plataforma': plataforma,
    'versao': versao,
    'compilacao': compilacao,
    'ambiente': ambiente,
    'dispositivo': dispositivo.toJson(),
    'rede': rede.toJson(),
  };
}
