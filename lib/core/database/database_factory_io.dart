import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as movel;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Android e iOS usam o SQLite do aparelho; computador usa FFI.
Future<(DatabaseFactory, String)> fabricaDoBanco() async {
  const arquivo = 'monstro_na_dieta.db';
  if (Platform.isAndroid || Platform.isIOS) {
    return (
      movel.databaseFactory,
      join(await movel.getDatabasesPath(), arquivo),
    );
  }
  sqfliteFfiInit();
  return (
    databaseFactoryFfi,
    join(await databaseFactoryFfi.getDatabasesPath(), arquivo),
  );
}
