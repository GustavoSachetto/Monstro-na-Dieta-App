import '../../../../core/log/log_result.dart';
import '../../../../core/log/app_logger.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/utensilio.dart';
import '../../domain/usecase/excluir_utensilio_usecase.dart';
import '../../domain/usecase/listar_utensilios_usecase.dart';
import '../../domain/usecase/salvar_utensilio_usecase.dart';

class UtensiliosState {
  final List<Utensilio> todos;
  final TipoUtensilio visivel;
  final Failure? falha;

  const UtensiliosState({
    this.todos = const [],
    this.visivel = TipoUtensilio.recipiente,
    this.falha,
  });

  List<Utensilio> doTipo(TipoUtensilio tipo) =>
      todos.where((u) => u.tipo == tipo).toList();
}

@lazySingleton
class UtensiliosBloc extends Cubit<UtensiliosState> {
  final AppLogger _log;
  final ListarUtensiliosUseCase _listar;
  final SalvarUtensilioUseCase _salvar;
  final ExcluirUtensilioUseCase _excluir;

  UtensiliosBloc(this._log, this._listar, this._salvar, this._excluir)
    : super(const UtensiliosState());

  List<Utensilio> get todos => state.todos;

  TipoUtensilio get visivel => state.visivel;

  List<Utensilio> doTipo(TipoUtensilio tipo) => state.doTipo(tipo);

  void ver(TipoUtensilio tipo) =>
      emit(UtensiliosState(todos: state.todos, visivel: tipo));

  Future<void> carregar() async {
    switch (await _listar().registrar(
      _log,
      'utensilios',
      'listar',
      soFalhas: true,
    )) {
      case Success(:final data):
        emit(UtensiliosState(todos: data, visivel: state.visivel));
      case Error(:final failure):
        emit(
          UtensiliosState(
            todos: state.todos,
            visivel: state.visivel,
            falha: failure,
          ),
        );
    }
  }

  Future<void> salvar(Utensilio utensilio) async {
    await _salvar(utensilio).registrar(_log, 'utensilios', 'salvar_utensilio');
    await carregar();
  }

  Future<void> excluir(int id) async {
    await _excluir(id).registrar(_log, 'utensilios', 'excluir_utensilio');
    await carregar();
  }
}
