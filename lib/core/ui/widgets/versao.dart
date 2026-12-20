import 'package:material_ui/material_ui.dart';

import '../../config/app_config.dart';
import '../theme/app_theme.dart';
import 'comuns.dart';
import '../l10n/l10n.dart';

/// "Versão x.y.z"; ao tocar, conta o que o app faz. Os dois textos vêm do
/// `.env`.
class VersaoApp extends StatelessWidget {
  const VersaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (AppConfig.versao.isEmpty) return const SizedBox.shrink();
    final descricao = AppConfig.descricao;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: descricao.isEmpty
              ? null
              : () => abrirFolha<void>(
                  context,
                  context.l10n.sobreOApp,
                  (_) => Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      descricao,
                      style: const TextStyle(color: Cores.cinza, height: 1.6),
                    ),
                  ),
                ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              context.l10n.versao(AppConfig.versao),
              style: estiloSub,
            ),
          ),
        ),
      ),
    );
  }
}
