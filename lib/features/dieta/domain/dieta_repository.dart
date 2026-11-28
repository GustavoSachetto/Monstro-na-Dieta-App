import 'avaliacao.dart';
import 'meta_dieta.dart';
import 'usuario.dart';

abstract interface class DietaRepository {
  Future<Usuario> obterUsuario();
  Future<void> salvarUsuario(Usuario usuario);
  Future<Avaliacao> ultimaAvaliacao();

  /// Uma avaliação por data: grava ou substitui.
  Future<void> salvarAvaliacao(Avaliacao avaliacao);
  Future<MetaDieta> metaAtual();

  /// A meta vale a partir de uma data; no mesmo dia, substitui.
  Future<void> salvarMeta(MetaDieta meta);
}
