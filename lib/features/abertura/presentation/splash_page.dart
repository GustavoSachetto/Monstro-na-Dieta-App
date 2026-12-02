import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/responsivo.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/carregando.dart';
import '../../../core/widgets/comuns.dart';
import '../domain/condicoes_aparelho.dart';
import '../../../core/l10n/l10n.dart';

/// Tela de abertura: confere o aparelho e só então mostra [child].
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    required this.verificador,
    required this.onEntrarOffline,
    required this.onAprovado,
    required this.child,
  });

  final VerificadorAparelho verificador;
  final VoidCallback onEntrarOffline;
  final VoidCallback onAprovado;
  final Widget child;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  /// Nulo enquanto verifica.
  List<String>? problemas;

  /// Falhou só por falta de rede.
  var podeSemRede = false;

  @override
  void initState() {
    super.initState();
    _verificar();
  }

  Future<void> _verificar() async {
    setState(() => problemas = null);
    // um tempo mínimo, para a abertura não piscar
    final minimo = Future<void>.delayed(const Duration(milliseconds: 800));
    final condicoes = await widget.verificador.verificar();
    await minimo;
    if (!mounted) return;
    if (condicoes.problemas.isEmpty) widget.onAprovado();
    setState(() {
      problemas = condicoes.problemas;
      podeSemRede = condicoes.soFaltaInternet;
    });
  }

  @override
  Widget build(BuildContext context) {
    final falhas = problemas;
    if (falhas != null && falhas.isEmpty) return widget.child;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Estreito(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 132,
                      height: 132,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Monstro na Dieta',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 28),
                  if (falhas == null) ...[
                    const Center(child: Carregando()),
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.verificandoAparelho,
                      textAlign: TextAlign.center,
                      style: estiloSub,
                    ),
                  ] else ...[
                    for (final falha in falhas) Aviso(falha),
                    const SizedBox(height: 8),
                    Botao(context.l10n.tentarDeNovo, onTap: _verificar),
                    if (podeSemRede) ...[
                      const SizedBox(height: 8),
                      Botao(
                        context.l10n.entrarOffline,
                        cor: Cores.campo,
                        corTexto: Cores.cinza,
                        onTap: () {
                          widget.onEntrarOffline();
                          setState(() => problemas = const []);
                        },
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
