import '../../../../core/log/log_result.dart';
import '../../../../core/log/app_logger.dart';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/ui/l10n/l10n.dart';
import '../../../../core/utils/result.dart';
import '../../domain/usecase/obter_idioma_usecase.dart';
import '../../domain/usecase/salvar_idioma_usecase.dart';

const idiomas = {'pt': 'Português', 'en': 'English'};

class IdiomaState {
  final Locale locale;

  const IdiomaState(this.locale);
}

@lazySingleton
class IdiomaBloc extends Cubit<IdiomaState> {
  final AppLogger _log;
  final ObterIdiomaUseCase _obter;
  final SalvarIdiomaUseCase _salvar;

  IdiomaBloc(this._log, this._obter, this._salvar)
    : super(const IdiomaState(idiomaPadrao));

  Locale get locale => state.locale;

  Future<void> carregar() async {
    final codigo = (await _obter()).dataOrNull;
    _usar(idiomas.containsKey(codigo) ? Locale('$codigo') : idiomaPadrao);
  }

  Future<void> definir(Locale novo) async {
    if (novo == locale || !idiomas.containsKey(novo.languageCode)) return;
    _usar(novo);
    await _salvar(novo.languageCode).registrar(
      _log,
      'idioma',
      'salvar_idioma',
      atributos: {'idioma': novo.languageCode},
    );
  }

  void _usar(Locale novo) {
    usarTextos(novo);
    emit(IdiomaState(novo));
  }
}
