import '../../model/avaliacao_model.dart';
import '../../model/meta_dieta_model.dart';
import '../../model/usuario_model.dart';

abstract class DietaLocalDataSource {
  Future<UsuarioModel> obterUsuario();

  Future<void> salvarUsuario(UsuarioModel usuario);

  Future<AvaliacaoModel> ultimaAvaliacao();

  Future<void> salvarAvaliacao(AvaliacaoModel avaliacao);

  Future<MetaDietaModel> metaAtual();

  Future<void> salvarMeta(MetaDietaModel meta);
}
