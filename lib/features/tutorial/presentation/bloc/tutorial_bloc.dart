import '../../../../core/log/log_result.dart';
import '../../../../core/log/app_logger.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../../domain/entity/passo_tutorial.dart';
import '../../domain/usecase/marcar_tutorial_visto_usecase.dart';
import '../../domain/usecase/verificar_tutorial_visto_usecase.dart';

class TutorialState {
  final bool visto;
  final int indice;

  const TutorialState({this.visto = true, this.indice = 0});

  PassoTutorial? get passo => visto ? null : passosDoTutorial[indice];

  bool get ultimo => indice == passosDoTutorial.length - 1;
}

@lazySingleton
class TutorialBloc extends Cubit<TutorialState> {
  final AppLogger _log;
  final VerificarTutorialVistoUseCase _verificar;
  final MarcarTutorialVistoUseCase _marcar;

  TutorialBloc(this._log, this._verificar, this._marcar)
    : super(const TutorialState());

  PassoTutorial? get passo => state.passo;

  int get indice => state.indice;

  bool get ultimo => state.ultimo;

  Future<void> carregar() async {
    final visto =
        (await _verificar().registrar(
          _log,
          'tutorial',
          'verificar_tutorial_visto',
          soFalhas: true,
        )).dataOrNull ??
        true;
    emit(TutorialState(visto: visto, indice: state.indice));
  }

  void rever() => emit(const TutorialState(visto: false));

  Future<void> proximo() async {
    if (state.ultimo) return encerrar();
    emit(TutorialState(visto: false, indice: state.indice + 1));
  }

  Future<void> encerrar() async {
    emit(TutorialState(visto: true, indice: state.indice));
    await _marcar().registrar(_log, 'tutorial', 'marcar_tutorial_visto');
  }
}
