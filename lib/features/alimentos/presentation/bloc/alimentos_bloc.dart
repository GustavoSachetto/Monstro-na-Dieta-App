import '../../../../core/log/log_result.dart';
import '../../../../core/log/app_logger.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/alimento.dart';
import '../../domain/usecase/excluir_alimento_usecase.dart';
import '../../domain/usecase/listar_alimentos_usecase.dart';
import '../../domain/usecase/salvar_alimento_usecase.dart';

class AlimentosState {
  final List<Alimento> todos;
  final Failure? falha;

  const AlimentosState({this.todos = const [], this.falha});

  List<Alimento> get ativos => todos.where((a) => a.ativo).toList();

  Alimento? porId(int? id) => todos.where((a) => a.id == id).firstOrNull;
}

@lazySingleton
class AlimentosBloc extends Cubit<AlimentosState> {
  final AppLogger _log;
  final ListarAlimentosUseCase _listar;
  final SalvarAlimentoUseCase _salvar;
  final ExcluirAlimentoUseCase _excluir;

  AlimentosBloc(this._log, this._listar, this._salvar, this._excluir)
    : super(const AlimentosState());

  List<Alimento> get todos => state.todos;

  List<Alimento> get ativos => state.ativos;

  Alimento? porId(int? id) => state.porId(id);

  Future<void> carregar() async {
    switch (await _listar().registrar(
      _log,
      'alimentos',
      'listar',
      soFalhas: true,
    )) {
      case Success(:final data):
        emit(AlimentosState(todos: data));
      case Error(:final failure):
        emit(AlimentosState(todos: state.todos, falha: failure));
    }
  }

  Future<void> salvar(Alimento alimento) async {
    await _salvar(alimento).registrar(_log, 'alimentos', 'salvar_alimento');
    await carregar();
  }

  Future<void> excluir(int id) async {
    await _excluir(id).registrar(_log, 'alimentos', 'excluir_alimento');
    await carregar();
  }
}
