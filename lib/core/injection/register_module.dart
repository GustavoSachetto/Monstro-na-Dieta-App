import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../database/app_database.dart';

@module
abstract class RegisterModule {
  @prod
  @preResolve
  @lazySingleton
  Future<Database> get database async {
    final (fabrica, caminho) = await fabricaDoBanco();
    return abrirBanco(fabrica, caminho);
  }

  @lazySingleton
  http.Client get httpClient => http.Client();
}
