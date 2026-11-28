import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/alimentos/presentation/alimentos_page.dart';
import '../../features/assistente/presentation/assistente_page.dart';
import '../../features/dieta/presentation/configuracoes_page.dart';
import '../../features/refeicoes/presentation/refeicoes_page.dart';
import '../../features/treino/presentation/treino_page.dart';
import '../../features/utensilios/presentation/utensilios_page.dart';
import '../di/injector.dart';
import '../widgets/barra_menu.dart';

/// Menu fixo; cada aba tem o seu navegador, para o menu continuar visível
/// nas telas de cadastro. Abre em Refeições, no centro.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  static const _itens = [
    ItemMenu('haltere', 'Treino'),
    ItemMenu('recipiente', 'Utensílios'),
    ItemMenu('refeicao', 'Refeições'),
    ItemMenu('alimento', 'Alimentos'),
    ItemMenu('ajustes', 'Config'),
  ];
  static const _paginas = <Widget>[
    TreinoPage(),
    UtensiliosPage(),
    RefeicoesPage(),
    AlimentosPage(),
    ConfiguracoesPage(),
  ];

  var aba = 2;
  var _navegador = GlobalKey<NavigatorState>();
  late final _observador = _Observador(() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  });

  void _ir(int nova) {
    Deps.of(context).assistente.fechar();
    // tocar numa aba sempre volta ao começo dela
    setState(() {
      aba = nova;
      _navegador = GlobalKey<NavigatorState>();
    });
  }

  @override
  Widget build(BuildContext context) {
    final assistente = Deps.of(context).assistente;
    return ListenableBuilder(
      listenable: assistente,
      builder: (context, _) {
        if (!assistente.aberto && assistente.consumirAlteracao()) {
          _navegador = GlobalKey<NavigatorState>();
        }
        final emSubtela = _navegador.currentState?.canPop() ?? false;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (saiu, _) async {
            if (saiu) return;
            if (assistente.aberto) {
              assistente.fechar();
            } else if (!await _navegador.currentState!.maybePop() && aba != 2) {
              _ir(2);
            }
          },
          child: Scaffold(
            body: Stack(
              children: [
                HeroControllerScope.none(
                  child: Navigator(
                    key: _navegador,
                    observers: [_Observador(_observador.mudou)],
                    onGenerateRoute: (_) =>
                        MaterialPageRoute<void>(builder: (_) => _paginas[aba]),
                  ),
                ),
                if (assistente.aberto)
                  const Positioned.fill(child: AssistentePage()),
                // o Tonhão não cobre os botões de salvar
                if (!assistente.aberto && !emSubtela)
                  Positioned(
                    right: 16,
                    bottom: 14,
                    child: Semantics(
                      label: 'Falar com o Tonhão',
                      button: true,
                      child: GestureDetector(
                        onTap: assistente.abrir,
                        child: Container(
                          width: 62,
                          height: 62,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFB13D), Color(0xFFE5533D)],
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x66E5533D),
                                blurRadius: 18,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: SvgPicture.asset(
                            'assets/images/tonhao/rosto.svg',
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            bottomNavigationBar: BarraMenu(
              itens: _itens,
              indice: aba,
              onTap: _ir,
            ),
          ),
        );
      },
    );
  }
}

class _Observador extends NavigatorObserver {
  _Observador(this.mudou);
  final VoidCallback mudou;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => mudou();

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => mudou();
}
