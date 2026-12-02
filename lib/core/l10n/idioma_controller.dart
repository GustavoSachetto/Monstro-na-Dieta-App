import 'package:flutter/widgets.dart';
import 'package:sqflite_common/sqlite_api.dart';

import 'l10n.dart';

/// Idiomas oferecidos, cada um escrito nele mesmo.
const idiomas = {'pt': 'Português', 'en': 'English'};

/// Idioma escolhido em Config, guardado no aparelho.
class IdiomaController extends ChangeNotifier {
  IdiomaController(this._db);

  final Database _db;

  static const _chave = 'idioma';

  Locale locale = idiomaPadrao;

  Future<void> carregar() async {
    final linhas = await _db.query(
      'preferencia',
      where: 'chave = ?',
      whereArgs: [_chave],
    );
    final codigo = linhas.firstOrNull?['valor'];
    _usar(idiomas.containsKey(codigo) ? Locale('$codigo') : idiomaPadrao);
  }

  Future<void> definir(Locale novo) async {
    if (novo == locale || !idiomas.containsKey(novo.languageCode)) return;
    _usar(novo);
    await _db.insert('preferencia', {
      'chave': _chave,
      'valor': novo.languageCode,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  void _usar(Locale novo) {
    locale = novo;
    usarTextos(novo);
    notifyListeners();
  }
}
