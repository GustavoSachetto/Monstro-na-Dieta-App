import '../../../../core/utils/result.dart';
import '../entity/avaliacao.dart';
import '../entity/meta_dieta.dart';
import '../entity/usuario.dart';

abstract interface class DietaRepository {
  Future<Result<Usuario>> obterUsuario();

  Future<Result<void>> salvarUsuario(Usuario usuario);

  Future<Result<Avaliacao>> ultimaAvaliacao();

  Future<Result<void>> salvarAvaliacao(Avaliacao avaliacao);

  Future<Result<MetaDieta>> metaAtual();

  Future<Result<void>> salvarMeta(MetaDieta meta);
}
