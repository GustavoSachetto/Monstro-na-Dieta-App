import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/responsivo.dart';
import '../../../features/alimentos/presentation/page/alimentos_page.dart';
import '../../../features/assistente/presentation/page/assistente_page.dart';
import '../../../features/dieta/presentation/page/configuracoes_page.dart';
import '../../../features/refeicoes/presentation/page/refeicoes_page.dart';
import '../../../features/treino/presentation/page/treino_page.dart';
import '../../../features/tutorial/presentation/widget/alvo_do_guia.dart';
import '../../../features/tutorial/presentation/widget/guia_tutorial.dart';
import '../../../features/tutorial/presentation/bloc/tutorial_bloc.dart';
import '../../../features/utensilios/presentation/page/utensilios_page.dart';
import '../../../features/abertura/presentation/bloc/conexao_bloc.dart';
import '../../../features/assistente/presentation/bloc/assistente_bloc.dart';
import '../widgets/barra_menu.dart';
import '../l10n/l10n.dart';

/// Menu fixo; cada aba tem o seu navegador, para o menu continuar visível
/// nas telas de cadastro. Abre em Refeições, no centro.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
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

  TutorialBloc? _tutorial;
  StreamSubscription<TutorialState>? _assinatura;
  int? _passoMostrado;
  var _contaNoTutorial = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tutorial != null) return;
    _tutorial = context.read<TutorialBloc>();
    _assinatura = _tutorial!.stream.listen((_) => _acompanharTutorial());
    _acompanharTutorial();
  }

  @override
  void dispose() {
    _assinatura?.cancel();
    super.dispose();
  }

  /// A cada passo abre a aba de que o Tonhão está falando.
  void _acompanharTutorial() {
    final guia = _tutorial!;
    final passo = guia.passo;
    final indice = passo == null ? null : guia.indice;
    if (indice == _passoMostrado) return;
    final encerrou = passo == null;
    _passoMostrado = indice;
    setState(() {
      aba = encerrou ? 2 : passo.aba;
      _contaNoTutorial = passo?.conta ?? false;
      _navegador = GlobalKey<NavigatorState>();
    });
  }

  void _ir(int nova) {
    context.read<AssistenteBloc>().fechar();
    setState(() {
      aba = nova;
      _navegador = GlobalKey<NavigatorState>();
    });
  }

  /// Sem internet ele fica cinza e só explica por quê.
  Widget _botaoDoTonhao(BuildContext context, bool semInternet) {
    final rosto = SvgPicture.asset('assets/images/tonhao/rosto.svg');
    return Semantics(
      label: context.l10n.falarComTonhao,
      button: true,
      enabled: !semInternet,
      child: GestureDetector(
        onTap: semInternet
            ? () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.tonhaoPrecisaInternet)),
              )
            : context.read<AssistenteBloc>().abrir,
        child: Container(
          width: 62,
          height: 62,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            gradient: LinearGradient(
              colors: semInternet
                  ? const [Color(0xFFC9CFCC), Color(0xFF9AA29E)]
                  : const [Color(0xFFFFB13D), Color(0xFFE5533D)],
            ),
            boxShadow: [
              BoxShadow(
                color: Color(semInternet ? 0x33000000 : 0x66E5533D),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: semInternet
              ? ColorFiltered(
                  colorFilter: const ColorFilter.matrix([
                    0.21, 0.72, 0.07, 0, 0, //
                    0.21, 0.72, 0.07, 0, 0, //
                    0.21, 0.72, 0.07, 0, 0, //
                    0, 0, 0, 1, 0,
                  ]),
                  child: rosto,
                )
              : rosto,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assistente = context.watch<AssistenteBloc>();
    final semInternet = context.watch<ConexaoBloc>().semInternet;
    final guia = context.watch<TutorialBloc>();
    return Builder(
      builder: (context) {
        if (!assistente.aberto && assistente.consumirAlteracao()) {
          _navegador = GlobalKey<NavigatorState>();
        }
        final emSubtela = _navegador.currentState?.canPop() ?? false;
        final larga = telaLarga(context);
        final t = context.l10n;
        final menu = BarraMenu(
          emPe: larga,
          marcar: (i, item) => AlvoDoGuia('menu_$i', child: item),
          itens: [
            ItemMenu('haltere', t.menuTreino),
            ItemMenu('recipiente', t.menuUtensilios),
            ItemMenu('refeicao', t.menuRefeicoes),
            ItemMenu('alimento', t.menuAlimentos),
            ItemMenu('ajustes', t.menuConfig),
          ],
          indice: aba,
          onTap: _ir,
        );
        final tela = PopScope(
          canPop: false,
          onPopInvokedWithResult: (saiu, _) async {
            if (saiu || guia.passo != null) return;
            if (assistente.aberto) {
              assistente.fechar();
            } else if (!await _navegador.currentState!.maybePop() && aba != 2) {
              _ir(2);
            }
          },
          child: Scaffold(
            body: Row(
              children: [
                if (larga) menu,
                Expanded(
                  child: Stack(
                    children: [
                      HeroControllerScope.none(
                        child: Navigator(
                          key: _navegador,
                          observers: [_Observador(_observador.mudou)],
                          onGenerateRoute: (_) {
                            final pagina = aba == 4
                                ? ConfiguracoesPage(conta: _contaNoTutorial)
                                : _paginas[aba];
                            return MaterialPageRoute<void>(
                              builder: (_) => pagina,
                            );
                          },
                        ),
                      ),
                      if (assistente.aberto)
                        larga
                            ? const Positioned(
                                top: 0,
                                bottom: 0,
                                right: 0,
                                width: 400,
                                child: Material(
                                  elevation: 12,
                                  child: AssistentePage(),
                                ),
                              )
                            : const Positioned.fill(child: AssistentePage()),
                      if (!assistente.aberto && !emSubtela)
                        Positioned(
                          right: 16,
                          bottom:
                              14 +
                              (larga
                                  ? MediaQuery.paddingOf(context).bottom
                                  : 0),
                          child: AlvoDoGuia(
                            'tonhao',
                            child: _botaoDoTonhao(context, semInternet),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: larga ? null : menu,
          ),
        );
        return Stack(
          children: [
            tela,
            if (guia.passo != null) Positioned.fill(child: GuiaTutorial(guia)),
          ],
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
