import 'package:flutter/foundation.dart';

import '../domain/alimento.dart';
import '../domain/alimento_repository.dart';

class AlimentosController extends ChangeNotifier {
  AlimentosController(this._repo);

  final AlimentoRepository _repo;
  List<Alimento> todos = const [];

  List<Alimento> get ativos => todos.where((a) => a.ativo).toList();

  Alimento? porId(int? id) => todos.where((a) => a.id == id).firstOrNull;

  Future<void> carregar() async {
    todos = await _repo.listar();
    notifyListeners();
  }

  Future<void> salvar(Alimento alimento) async {
    await _repo.salvar(alimento);
    await carregar();
  }

  Future<void> excluir(int id) async {
    await _repo.excluir(id);
    await carregar();
  }
}
