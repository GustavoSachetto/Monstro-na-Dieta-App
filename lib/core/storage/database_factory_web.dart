import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Na web o SQLite roda em WebAssembly (arquivos em `web/`).
Future<(DatabaseFactory, String)> fabricaDoBanco() async =>
    (databaseFactoryFfiWeb, 'monstro_na_dieta.db');
