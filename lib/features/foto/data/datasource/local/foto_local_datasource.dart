import 'package:sqflite_common/sqlite_api.dart';

import '../../model/foto_model.dart';

abstract class FotoLocalDataSource {
  Future<Map<int, List<FotoModel>>> porDono(DatabaseExecutor db, String coluna);

  Future<FotoModel?> primeiraDoRegistro(DatabaseExecutor db, int registroId);

  Future<void> inserir(
    DatabaseExecutor db,
    String coluna,
    int donoId,
    List<FotoModel> fotos,
  );
}
