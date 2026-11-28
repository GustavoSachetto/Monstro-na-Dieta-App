import 'package:flutter/foundation.dart';

import '../domain/passos.dart';

/// Guia do primeiro acesso: aparece até ser concluído ou pulado.
class TutorialController extends ChangeNotifier {
  TutorialController(this._repo);

  final TutorialRepository _repo;

  var _visto = true;
  var indice = 0;

  PassoTutorial? get passo => _visto ? null : passosDoTutorial[indice];

  bool get ultimo => indice == passosDoTutorial.length - 1;

  Future<void> carregar() async {
    _visto = await _repo.visto();
    notifyListeners();
  }

  /// Mostra o guia de novo, do começo.
  void rever() {
    _visto = false;
    indice = 0;
    notifyListeners();
  }

  Future<void> proximo() async {
    if (ultimo) return encerrar();
    indice++;
    notifyListeners();
  }

  /// Concluiu ou pulou: não aparece de novo.
  Future<void> encerrar() async {
    _visto = true;
    notifyListeners();
    await _repo.marcarVisto();
  }
}
