import 'package:flutter/foundation.dart';

import '../domain/utensilio.dart';
import '../domain/utensilio_repository.dart';

class UtensiliosController extends ChangeNotifier {
  UtensiliosController(this._repo);

  final UtensilioRepository _repo;
  List<Utensilio> todos = const [];

  /// Lado do alternador que está aberto.
  TipoUtensilio visivel = TipoUtensilio.recipiente;

  List<Utensilio> doTipo(TipoUtensilio tipo) =>
      todos.where((u) => u.tipo == tipo).toList();

  void ver(TipoUtensilio tipo) {
    visivel = tipo;
    notifyListeners();
  }

  Future<void> carregar() async {
    todos = await _repo.listar();
    notifyListeners();
  }

  Future<void> salvar(Utensilio utensilio) async {
    await _repo.salvar(utensilio);
    await carregar();
  }

  Future<void> excluir(int id) async {
    await _repo.excluir(id);
    await carregar();
  }
}
