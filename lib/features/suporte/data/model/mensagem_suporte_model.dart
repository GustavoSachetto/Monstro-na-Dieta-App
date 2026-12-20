import '../../domain/entity/mensagem_suporte.dart';

class MensagemSuporteModel {
  final bool doUsuario;
  final String texto;
  final String criadoEm;

  const MensagemSuporteModel({
    required this.doUsuario,
    required this.texto,
    required this.criadoEm,
  });

  factory MensagemSuporteModel.fromMap(Map<String, Object?> l) =>
      MensagemSuporteModel(
        doUsuario: l['do_usuario'] == 1,
        texto: l['texto'] as String,
        criadoEm: l['criado_em'] as String,
      );

  Map<String, Object?> toMap(int usuarioId) => {
    'usuario_id': usuarioId,
    'do_usuario': doUsuario ? 1 : 0,
    'texto': texto,
    'criado_em': criadoEm,
  };

  MensagemSuporte toEntity() => MensagemSuporte(
    doUsuario: doUsuario,
    texto: texto,
    criadoEm: DateTime.parse(criadoEm),
  );

  factory MensagemSuporteModel.fromEntity(MensagemSuporte e) =>
      MensagemSuporteModel(
        doUsuario: e.doUsuario,
        texto: e.texto,
        criadoEm: e.criadoEm.toIso8601String(),
      );
}
