import 'package:sqflite_common/sqlite_api.dart';

import '../../model/dia_model.dart';

abstract class DiaLocalDataSource {
  Future<int> obterOuCriar(DatabaseExecutor db, int usuarioId, String data);

  Future<int> refeicoesAtivas(DatabaseExecutor db, int usuarioId);

  Future<DiaModel?> porData(DatabaseExecutor db, int usuarioId, String data);

  Future<void> atualizarPrevistasDeHoje(DatabaseExecutor db, int usuarioId);

  Future<void> salvarKcalTreino(
    DatabaseExecutor db,
    int usuarioId,
    String data,
    int kcal,
  );

  Future<List<ResumoDiaModel>> resumos(DatabaseExecutor db, int usuarioId);
}
