import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';

export '../../../l10n/app_localizations.dart';

const idiomaPadrao = Locale('pt');

AppLocalizations _textos = lookupAppLocalizations(idiomaPadrao);

/// Textos no idioma em uso, para o que não tem [BuildContext]: domínio,
/// notificações e mensagens criadas fora das telas.
AppLocalizations get textos => _textos;

void usarTextos(Locale idioma) => _textos = lookupAppLocalizations(idioma);

extension TextosDaTela on BuildContext {
  /// Nas telas, prefira este: ela se refaz quando o idioma muda.
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ?? textos;
}
