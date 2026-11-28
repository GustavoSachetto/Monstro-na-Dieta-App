import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';

/// Etiqueta no topo direito, em todas as telas, quando não é produção.
class FaixaDeAmbiente extends StatelessWidget {
  const FaixaDeAmbiente({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ambiente = AppConfig.ambiente;
    final cores = switch (ambiente) {
      Ambiente.dev => const [Color(0xFF4A9BFF), Color(0xFF1E5FD0)],
      Ambiente.hml => const [Color(0xFFFF6B5E), Color(0xFFCF2E2A)],
      Ambiente.mock => const [Color(0xFFA8B1AD), Color(0xFF5F6966)],
      Ambiente.prd => null,
    };
    if (cores == null) return child;
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        child,
        // pendurada na barra de status, acima do botão do cabeçalho
        Positioned(
          top: MediaQuery.paddingOf(context).top,
          right: 22,
          child: IgnorePointer(
            child: _Etiqueta(ambiente.name.toUpperCase(), cores),
          ),
        ),
      ],
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto, this.cores);

  final String texto;
  final List<Color> cores;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: Container(
      padding: const EdgeInsets.fromLTRB(18, 2, 18, 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cores.last, cores.first],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
        boxShadow: [
          BoxShadow(
            color: cores.last.withValues(alpha: .35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        texto,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          height: 1.15,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    ),
  );
}
