import '../../model/sessao_model.dart';

abstract class SessaoLocalDataSource {
  Future<SessaoModel?> atual();

  Future<SessaoModel> abrir(String email, String provedor);

  Future<void> encerrar();
}
